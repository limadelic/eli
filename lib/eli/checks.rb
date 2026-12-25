module Eli
  module Checks
    def self.keys(data)
      shapes = table.to_h { |name, kind| [name, kind.keys(data[name])] }
      shapes.merge('file' => :text)
    end

    def self.per_region
      singles = table.reject { |_, kind| kind.whole? }
      singles.transform_values { |kind| kind.keys(nil) }
    end

    def self.table
      constants.to_h { |name| [name.to_s.downcase, const_get(name)] }
    end
  end
end
