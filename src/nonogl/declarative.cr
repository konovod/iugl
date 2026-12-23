require "./base"

module GUI
  # Matches the declarations produced while one parent's DSL block runs
  # against the children that parent already has.
  class RenderFrame
    getter owner : Component
    getter order = [] of Component

    @old_all : Array(Component)
    @old_unkeyed = [] of Component
    @old_keyed = Hash(Key, Array(Component)).new
    @used = Set(Component).new
    @new_keys = Hash(Key, Bool).new
    @unkeyed_cursor = 0

    def initialize(@owner : Component)
      @old_all = @owner.children.dup
      @old_all.each do |child|
        next unless child.alive?
        if key = child.gui_key
          (@old_keyed[key] ||= [] of Component) << child
        else
          @old_unkeyed << child
        end
      end
    end

    def check_key!(key : Key?)
      return unless key
      if @new_keys.has_key?(key)
        raise ArgumentError.new("duplicate child key #{key.inspect} under #{@owner.class}")
      end
      @new_keys[key] = true
    end

    # Keyed children match by class+key anywhere in the old sibling list.
    # Unkeyed children match positionally among unkeyed siblings. A class
    # mismatch at an unkeyed position consumes that old slot.
    def match(klass : Component.class, key : Key?) : Component?
      if key
        if candidates = @old_keyed[key]?
          candidates.each do |child|
            next if @used.includes?(child)
            next unless child.alive? && child.class == klass
            @used.add(child)
            return child
          end
        end
        return nil
      end

      while @unkeyed_cursor < @old_unkeyed.size
        child = @old_unkeyed[@unkeyed_cursor]
        @unkeyed_cursor += 1
        next unless child.alive?
        if child.class == klass
          @used.add(child)
          return child
        end
        return nil
      end
      nil
    end

    def accept(item : Component)
      @order << item
    end

    def unmatched : Array(Component)
      @old_all.select { |child| child.alive? && !@used.includes?(child) }
    end
  end

  # One successful-or-aborted tree reconciliation. New nodes are attached as
  # they are declared; old nodes are only destroyed after every block returned.
  class RenderPass
    @frames : Array(RenderFrame)
    @all_frames : Array(RenderFrame)

    def initialize
      @frames = [] of RenderFrame
      @all_frames = [] of RenderFrame
    end

    def reset
      @frames.clear
      @all_frames.clear
    end

    def current_frame : RenderFrame
      @frames.last? || raise "DSL call outside a declarative render frame"
    end

    def enter_children(owner : Component, &)
      frame = RenderFrame.new(owner)
      @frames << frame
      @all_frames << frame
      begin
        yield
      ensure
        @frames.pop
      end
      frame
    end

    def enter_child(item : Component, &)
      frame = RenderFrame.new(item)
      @frames << frame
      @all_frames << frame
      begin
        yield
      ensure
        @frames.pop
      end
      frame
    end

    def commit
      trash = [] of Component
      @all_frames.each { |frame| trash.concat(frame.unmatched) }
      seen = Set(Component).new
      trash.each do |component|
        next unless component.alive?
        next if seen.includes?(component)
        seen.add(component)
        component.destroy
      end

      @all_frames.each do |frame|
        owner = frame.owner
        next unless owner.alive?
        desired = frame.order.select &.alive?
        # Components attached by imperative escapes during the block are not
        # part of the declaration; keep them alive at the end.
        current = owner.children.dup
        current.select! &.alive?
        extras = current.reject { |child| desired.includes?(child) }
        target = desired + extras
        apply_order(owner, current, target)
      end
    end

    private def apply_order(owner : Component, current : Array(Component), target : Array(Component))
      i = 0
      while i < target.size
        if current[i] == target[i]
          i += 1
          next
        end
        wanted = target[i]
        j = current.index(wanted)
        break unless j
        current.delete_at(j)
        current.insert(i, wanted)
        if owner.handle != 0 && wanted.handle != 0
          NONOGL.move_node(wanted.handle, owner.handle, i)
        end
        i += 1
      end
      owner.children.clear
      target.each { |child| owner.children << child }
    end
  end

  PASS = RenderPass.new
  @@render_pass : RenderPass? = nil

  def self.render_pass : RenderPass?
    @@render_pass
  end

  def self.render_region(host : Component, block : Proc(Nil))
    pass = PASS
    pass.reset
    previous = @@render_pass
    @@render_pass = pass
    begin
      pass.enter_children(host) { block.call }
      pass.commit
      flush_property_updates
    ensure
      @@render_pass = previous
      pass.reset
    end
  end

  # Called once per frame before the native frame is drawn. Structural passes
  # and property flushes are separate: a property setter only needs the latter.
  def self.apply_updates
    flush_property_updates

    if STATE.redraw_all
      STATE.redraw_all = false
      REGIONS.each &.invalidate
    end

    pending = INVALID_REGIONS.to_a
    INVALID_REGIONS.clear
    pending.each do |region|
      region.render_now if region.alive? && region.has_render_block?
    end

    flush_property_updates
  end
end
