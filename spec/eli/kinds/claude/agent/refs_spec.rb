require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Refs do
          let(:agent) { '/a/moon/.claude/agents/mars.md' }
          let(:outside) { '/a/moon/agents/mars.md' }
          let(:subfolder) { '/a/moon/.claude/agents/team/mars.md' }
          let(:missing) { 'skills: pluto' }

          before do
            {
              'sol' => '/a/moon',
              'pluto' => nil,
              'mars' => nil,
              'venus' => '/a',
              'nova' => '/h'
            }.each do |name, at|
              skill(name, at)
            end
          end

          def skill(name, at = nil)
            %w[/a/moon /a / /h].each do |dir|
              path = File.join(dir, '.claude', 'skills', name, 'SKILL.md')
              stub(File).file?(path) { dir == at }
            end
          end

          def doc(yaml, broken: false, tagged: false)
            found = Object.new
            stub(found).broken? { broken }
            stub(found).tagged? { tagged }
            stub(found).field('skills') { field(yaml) }
            found
          end

          def field(yaml)
            text = "name: mars\ndescription: Fixture.\n#{yaml}"
            value = Psych.load(text, aliases: true)['skills']
            [value, Psych.parse(text).root.children.last]
          end

          def check(yaml, file: agent, **flags)
            described_class.new(doc(yaml, **flags), file, '/h').findings
              .map { |finding| "#{finding.line} #{finding.text}" }
          end

          {
            'reports a skill of the agent that does not exist' => [
              'skills: pluto', ['4 skills pluto does not exist']
            ],
            'finds a skill beside the agent' => ['skills: sol', []],
            'finds a skill above the agent' => ['skills: venus', []],
            'finds a skill in home' => ['skills: nova', []],
            'does not check a skills value that is a number' =>
              ['skills: 5', []],
            'checks each name of a skills string split by commas' => [
              'skills: pluto , mars',
              ['4 skills pluto does not exist', '4 skills mars does not exist']
            ],
            'does not check a list item that is not a string' => [
              "skills:\n  - 5\n  - pluto", ['6 skills pluto does not exist']
            ],
            'is clean for an empty skills list' => ['skills: []', []],
            'does not check an empty skill name or one with a colon' => [
              "skills:\n  - ''\n  - mars:sol", []
            ],
            'does not check a skills list that is an alias' => [
              "list: &s\n  - pluto\nskills: *s", []
            ],
            'gives a finding for a skill name with a null byte' => [
              'skills: "pluto\0sol"', ["4 skills pluto\0sol does not exist"]
            ]
          }.each do |title, (yaml, lines)|
            it(title) { expect(check(yaml)).to eq(lines) }
          end

          it 'does not check an agent outside a .claude/agents folder' do
            expect(check(missing, file: outside)).to eq([])
          end

          it 'does not check an agent in a subfolder of .claude/agents' do
            expect(check(missing, file: subfolder)).to eq([])
          end

          it 'is clean for a doc that is broken' do
            expect(check(missing, broken: true)).to eq([])
          end

          it 'is clean for a doc that is tagged' do
            expect(check("skills: !!seq\n  - pluto", tagged: true)).to eq([])
          end
        end
      end
    end
  end
end
