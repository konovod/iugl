require "./ffi"

module GUI
  # :nodoc:
  def Bool.new(x : Bool)
    x
  end

  class Component
    def al(x : IUGL::Align)
      x
    end
  end
end
