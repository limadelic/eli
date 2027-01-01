require_relative '../../config/disk'
require_relative '../../output/finding'
require_relative '../features'
require_relative '../reader'
require_relative 'key'

module Eli
  module Cukes
    module Dsl
      class Uses
        include Config
        Finding = Output::Finding

        def initialize(dir, path)
          @dir = dir
          @path = path
        end

        def of(key)
          rx = Key.new(key).regexp
          cukes.select { |hit| rx.match?(hit.text) }
        rescue RegexpError
          []
        end

        private

        def cukes
          Features.new(@dir).files(@path).sort.flat_map { |file| steps(file) }
        end

        def steps(file)
          Reader.new(Disk.read(full(file)).lines).scenarios.flat_map do |scene|
            scene.steps.map { |step| hit(step, file) }
          end
        end

        def hit(step, file)
          Finding.new(step.line, nil, step.text, file)
        end

        def full(file)
          Disk.expand(file, @dir)
        end
      end
    end
  end
end
