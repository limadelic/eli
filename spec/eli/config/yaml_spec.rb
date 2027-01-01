require_relative '../../spec_helper'

module Eli
  module Config
    RSpec.describe Yaml do
      yaml = described_class
      root = ->(text) { yaml.parse(text).root }

      {
        'tells a scalar' => [root.call('a'), :scalar?],
        'tells a mapping' => [root.call("a: 1\n"), :mapping?],
        'tells a list' => [root.call("- a\n"), :list?],
        'tells an alias' =>
          [root.call("a: &m 1\nb: *m\n").children.last, :alias?]
      }.each do |title, (node, kind)|
        it(title) { expect(yaml.send(kind, node)).to be true }
      end

      {
        'keeps yes and no as text' =>
          ["a: yes\nb: no\n", { 'a' => 'yes', 'b' => 'no' }],
        'keeps off and on as text' =>
          ["a: off\nb: on\n", { 'a' => 'off', 'b' => 'on' }],
        'keeps a date as text' =>
          ["a: 2026-01-02\n", { 'a' => '2026-01-02' }],
        'parses a number and a boolean' =>
          ["a: 1\nb: true\n", { 'a' => 1, 'b' => true }]
      }.each do |title, (text, settings)|
        it(title) { expect(yaml.settings(text)).to eq settings }
      end

      it('dumps block yaml with no marker') do
        expect(yaml.dump('a' => { 'b' => 1 })).to eq("a:\n  b: 1\n")
      end

      {
        'breaks on yaml that does not parse' => "a: [\n",
        'breaks on a key written two times' => "a: 1\na: 2\n"
      }.each do |title, text|
        it(title) { expect { yaml.load(text) }.to raise_error(Broken) }
      end

      fault = lambda do |text|
        yaml.load(text)
      rescue Broken => error
        error.line
      end
      block = "a: 1\nb:\n  c: 1\n d: 2\n"

      it('finds the line of a block fault') { expect(fault[block]).to eq 4 }
    end
  end
end
