require_relative 'check'
require_relative '../heads'
module Eli
  module Claude
    module Local
      module Rules
        class Fork < Check
          LOCKED = [LOCALS, SINGLE].freeze
          RULE = '- A fork starts with "## Riley". ' \
                 'Then "## Todo" and "## Rules", in that order.'

          def initialize(sections)
            super(nil)
            @sections = sections
          end

          def pairs(heads)
            untitled = Heads.untitled(heads)
            found = locks(untitled) + aliens(untitled)
            found + missing(heads) + misplaced(heads) + strays(heads)
          end

          private

          def locks(untitled)
            heads = untitled.select { |head| LOCKED.include?(head.text) }
            heads.map { |head| [head.line, say(head, 'is not for a fork')] }
          end

          def aliens(untitled)
            known = [*@sections, SINGLE, PLANS]
            heads = untitled.reject { |head| known.include?(head.text) }
            heads.map do |head|
              [head.line, not_section(head, choice(@sections.drop(1)))]
            end
          end

          def say(head, reason)
            %("#{head.shown}" #{reason}, use #{choice(@sections.drop(1))})
          end

          def missing(heads)
            return [] if heads.any? { |head| head.text == RILEY }

            [[1, %(a fork has no "#{RILEY}")]]
          end

          def misplaced(heads)
            riley = heads.find { |head| head.text == RILEY }
            return [] if riley.nil? || first_known(heads).equal?(riley)

            [[riley.line, %("#{RILEY}" must be the first section of a fork)]]
          end

          def first_known(heads)
            Heads.untitled(heads).find do |head|
              [RILEY, TODO, RULES].include?(head.text)
            end
          end

          def strays(heads)
            plans = Heads.untitled(heads).select do |head|
              head.text == PLANS && after(heads, head) != RILEY
            end
            plans.map { |head| [head.line, lost] }
          end

          def lost
            %("#{PLANS}" must come right after "#{RILEY}")
          end

          def after(heads, head)
            index = heads.index { |other| other.equal?(head) }
            heads[0...index].last&.text
          end
        end
      end
    end
  end
end
