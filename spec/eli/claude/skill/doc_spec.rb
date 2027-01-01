require_relative '../../../spec_helper'

module Eli
  module Claude
    module Skill
      RSpec.describe Doc do
        alias_yaml = "base: &mars moon\n*mars: 1\nskills: pluto\n".freeze
        alias_key_yaml = "base: &mars skills\n*mars : pluto\n".freeze
        merge_yaml = <<~YAML.freeze
          base: &b
            name: mars
            description: Fixture.
          <<: *b
        YAML
        folded = <<~YAML.freeze
          a: >
            #{'moon' * 128}
            #{'moon' * 128}
        YAML
        bomb_yaml = <<~YAML.freeze
          a: &a [x, x, x, x, x, x, x, x, x, x]
          b: &b [*a, *a, *a, *a, *a, *a, *a, *a, *a, *a]
          c: &c [*b, *b, *b, *b, *b, *b, *b, *b, *b, *b]
          name: *c
        YAML

        def doc(yaml)
          described_class.new(yaml)
        end

        def node(yaml, id, kind)
          doc(yaml).field(id)&.last&.public_send(kind)
        end

        {
          'is broken for yaml that does not parse' => ["a: [\n", true],
          'is broken for a key written two times in a nested map' => [
            "x:\n  a: 1\n  a: 2\n", true
          ],
          'is broken for a key written two times' => ["a: 1\na: 2\n", true],
          'is broken for a symbol' => ["a: :mars\n", true],
          'is broken for an alias with no anchor' => ["a: *mars\n", true],
          'is not broken for a good map' => ["a: 1\n", false],
          'is not broken for an alias with an anchor' =>
            ["a: &m 1\nb: *m\n", false],
          'is not broken for a date' => ["d: 2026-12-26\n", false],
          'is not broken for a time' => ["t: 2026-12-26 10:00:00\n", false],
          'is not broken for a tagged yaml' => ["a: !!str 1\n", false],
          'is not broken for a list' => ["- a\n", false]
        }.each do |title, (yaml, expected)|
          it title do
            expect(doc(yaml).broken?).to eq(expected)
          end
        end

        let(:fault) { doc("name: [mars\n").broken }
        let(:colon) { doc("name: mars\ndescription: a: b\n").broken }
        let(:problem) { "did not find expected ',' or ']'" }

        it('keeps the line of the fault') { expect(fault.line).to eq(1) }
        it('keeps the problem') { expect(fault.message).to eq(problem) }
        it('keeps the line of a colon') { expect(colon.line).to eq(2) }

        let(:twice) { doc("name: twice\nname: again\n").broken }

        it('names the key written two times') do
          expect(twice.message).to eq('key name is written two times')
        end

        it('gives the line of the key written two times') do
          expect(twice.line).to eq(2)
        end

        {
          'is tagged for a core tag' => ["a: !!str 1\n", true],
          'is tagged for a local tag' => ["a: !mars 1\n", true],
          'is not tagged for a plain value' => ["a: 1\n", false]
        }.each do |title, (yaml, expected)|
          it title do
            expect(doc(yaml).tagged?).to eq(expected)
          end
        end

        {
          'gives the line and tag of a core tag' => [
            "a: 1\nb: !!str 2\n", [[3, '!!str']]
          ],
          'gives the line and tag of a tag on a list' => [
            "name: mars\ndescription: x\nskills: !!seq\n  - pluto\n",
            [[4, '!!seq']]
          ],
          'gives the line and tag of a local tag' =>
            ["a: !mars 1\n", [[2, '!mars']]],
          'gives no tags for a plain map' => ["a: 1\n", []]
        }.each do |title, (yaml, expected)|
          it title do
            expect(doc(yaml).tags).to eq(expected)
          end
        end

        {
          'is nested for a map value' => ["a:\n  b: 1\n", 'a', true],
          'is nested for a list value' => ["a:\n  - 1\n", 'a', true],
          'is not nested for a string' => ["a: moon\n", 'a', false],
          'is not nested for a key that is not there' =>
            ["a: moon\n", 'b', false],
          'is not nested for a yaml that is a list' =>
            ["- pluto\n", 'skills', false],
          'is nested for a quoted key' => ["\"a\": {}\n", 'a', true],
          'is nested for an alias to a map' =>
            ["b: &b\n  a: 1\nd: *b\n", 'd', true],
          'is nested for an alias bomb' => [bomb_yaml, 'name', true]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).nested?(id)).to eq(expected)
          end
        end

        {
          'gives the string of a string' => ["a: moon\n", 'a', 'moon'],
          'strips a quoted string' => ["a: ' moon '\n", 'a', 'moon'],
          'gives the text of a number' => ["a: 5\n", 'a', '5'],
          'gives the text of a date' =>
            ["d: 2026-12-26\n", 'd', '2026-12-26'],
          'gives an empty value for a list' => ["a:\n  - 1\n", 'a', ''],
          'gives an empty value for a map' => ["a:\n  b: 1\n", 'a', ''],
          'gives an empty value for a key that is not there' => [
            "a: moon\n", 'b', ''
          ],
          'gives an empty value for a yaml that is a list' => [
            "- pluto\n", 'skills', ''
          ],
          'gives an empty value for a null' => ["a:\n", 'a', ''],
          'gives an empty value for an empty string' =>
            ["a: \"\"\n", 'a', ''],
          'gives the text of a block of two lines' => [
            "a: |\n  mars\n  moon\n", 'a', "mars\nmoon"
          ],
          'gives a folded block as one line' => [
            folded, 'a', "#{'moon' * 128} #{'moon' * 128}"
          ],
          'gives the text of a quoted string with a colon' => [
            "a: \"mars: moon\"\n", 'a', 'mars: moon'
          ],
          'gives the value of a merge key' => [merge_yaml, 'name', 'mars'],
          'gives the value of an alias to a string' => [
            "base: &long moon\nname: *long\n", 'name', 'moon'
          ]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).value(id)).to eq(expected)
          end
        end

        {
          'gives the line of a key' => ["a: 1\nb: 2\n", 'b', 3],
          'gives the line of a plain key after an alias key' => [
            alias_yaml, 'skills', 4
          ],
          'gives the line of a key that is an alias' =>
            [alias_key_yaml, 'skills', 3],
          'gives line 1 for a key that is not there' => ["a: 1\n", 'b', 1],
          'gives the line of a quoted key' => ["a: 1\n\"b\": 2\n", 'b', 3],
          'gives the line of a key after a key that is not plain text' => [
            "? [a, b]\n: c\nb: 2\n", 'b', 4
          ],
          'gives the line of a key with a space before its colon' => [
            "name: moon\ndescription : [mars]\n", 'description', 3
          ]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).line(id)).to eq(expected)
          end
        end

        {
          'gives the value of a string' => ["a: moon\n", 'a', 'moon'],
          'gives the value of a number' => ["a: 5\n", 'a', 5],
          'gives the value of a list' => ["a:\n  - 1\n", 'a', [1]],
          'gives the value of a plain key after an alias key' => [
            alias_yaml, 'skills', 'pluto'
          ],
          'gives the value of a key that is an alias' => [
            alias_key_yaml, 'skills', 'pluto'
          ],
          'gives no value for a tagged field' => ["a: !mars 1\n", 'a', nil],
          'gives no field for a key that is not there' =>
            ["a: moon\n", 'b', nil]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).field(id)&.first).to eq(expected)
          end
        end

        {
          'gives the start line of a string node' => ["a: moon\n", 'a', 0],
          'gives the start line of a string on line 2' =>
            ["a: 1\nb: moon\n", 'b', 1],
          'gives the start line of a plain key after an alias key' => [
            alias_yaml, 'skills', 2
          ],
          'gives the start line of a value under a key that is an alias' => [
            alias_key_yaml, 'skills', 1
          ]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).field(id).last.start_line).to eq(expected)
          end
        end

        {
          'gives a scalar node for a string' =>
            ["a: moon\n", 'a', :scalar?, true],
          'gives a sequence node for a list' =>
            ["a:\n  - 1\n", 'a', :sequence?, true],
          'gives no node for a key that is not there' =>
            ["a: moon\n", 'b', :scalar?, nil]
        }.each do |title, (yaml, id, kind, expected)|
          it title do
            expect(node(yaml, id, kind)).to eq(expected)
          end
        end

        {
          'reads a list as no fields' => ["- a\n- b\n", 'a', nil],
          'reads a text as no fields' => ["moon\n", 'a', nil]
        }.each do |title, (yaml, id, expected)|
          it title do
            expect(doc(yaml).field(id)).to eq(expected)
          end
        end
      end
    end
  end
end
