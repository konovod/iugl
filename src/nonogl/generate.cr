require "./libnonogui"

private def fine_name(s)
  return s if s == "RES"
  s = s.gsub(/\..{0,4}$/, "")
  s = s.chars.select { |c| c.to_s =~ /[[:alnum:]_]/ }.join
  s = "id_" + s if s == "" || s[0] =~ /[[:digit:]]/
  s.capitalize
end

# Generates image constants in the same sorted order as ngl_load_images().
# The native side loads every *.png from resources/ sorted by file name.
private class Generator
  @res_ids = 0
  @indent = 0
  @basedir = ""
  @io : IO

  def print(s)
    @io.puts "#{" " * @indent}#{s}"
  end

  def initialize(path, @io : IO)
    @basedir = path + "/"
    print "module RES"
    @indent += 2
    list = [] of String
    Dir.each(@basedir) do |item|
      next if item == "." || item == ".."
      list << item unless Dir.exists?(@basedir + item)
    end
    list.sort!
    list.each do |item|
      next unless item.downcase.ends_with?(".png")
      print "#{fine_name(item)} = GUI::Image.new(#{@res_ids})"
      @res_ids += 1
    end
    print "IMAGES_DIR = \"#{path}\""
    print "IMAGES_CHECKSUM = \"\""
    @indent -= 2
    print "end"
  end
end

Generator.new(ARGV[0], STDOUT)
