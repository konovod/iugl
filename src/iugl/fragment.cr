require "./base"

module GUI
  class Fragment < Customizable
    # :nodoc:
    def create_handle(parent) : IUGL::MyComponent
      IUGL::MyComponent.new(0)
    end

    def initialize
    end
  end
end
