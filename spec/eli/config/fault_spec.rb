require_relative '../../spec_helper'

module Eli
  module Config
    RSpec.describe Fault do
      {
        'an unknown key at the top' => [
          { 'moon' => 1 }, { 'lines' => :number }, 'moon: unknown key'
        ],
        'an unknown key three maps deep' => [
          { 'a' => { 'b' => { 'c' => { 'moon' => 1 } } } },
          { 'a' => { 'b' => { 'c' => {} } } },
          'a.b.c.moon: unknown key'
        ],
        'a number that is text' => [
          { 'lines' => 'ten' }, { 'lines' => :number }, 'lines: wants a number'
        ],
        'a number that is nil' => [
          { 'lines' => nil }, { 'lines' => :number }, 'lines: wants a number'
        ],
        'a number that is negative' => [
          { 'lines' => -1 }, { 'lines' => :number }, 'lines: wants a number'
        ],
        'a number that is a float' => [
          { 'lines' => 1.5 }, { 'lines' => :number }, 'lines: wants a number'
        ],
        'a text that is a number' => [
          { 'mark' => 3 }, { 'mark' => :text }, 'mark: wants a text'
        ],
        'a map that is nil' => [
          { 'bullets' => nil }, { 'bullets' => { 'max' => :number } },
          'bullets: wants a map'
        ],
        'a map that is a number' => [
          { 'bullets' => 3 }, { 'bullets' => { 'max' => :number } },
          'bullets: wants a map'
        ],
        'an exist that is another word' => [
          { 'links' => 'nope' }, { 'links' => 'exist' }, 'links: wants exist'
        ],
        'a bool that is text' => [
          { 'required' => 'x' }, { 'required' => :bool },
          'required: wants true or false'
        ],
        'a list that is text' => [
          { 'branches' => 'main' }, { 'branches' => :list },
          'branches: wants a list'
        ],
        'an empty key that is unknown' => [
          { '' => 3 }, { 'lines' => :number }, '"": unknown key'
        ],
        'an empty key with a wrong value' => [
          { '' => 'x' }, { '' => :number }, '"": wants a number'
        ],
        'a number wrong in a map' => [
          { 'bullets' => { 'max' => 'ten' } },
          { 'bullets' => { 'max' => :number } },
          'bullets.max: wants a number'
        ],
        'with no fault: a number' => [
          { 'lines' => 10 }, { 'lines' => :number }, nil
        ],
        'with no fault: an exist' => [
          { 'links' => 'exist' }, { 'links' => 'exist' }, nil
        ],
        'with no fault: a list' => [
          { 'branches' => ['main'] }, { 'branches' => :list }, nil
        ],
        'with no fault: a bool' => [
          { 'required' => true }, { 'required' => :bool }, nil
        ],
        'with no fault: nothing said' => [{}, { 'lines' => :number }, nil]
      }.each do |name, (data, shape, want)|
        context name do
          subject(:text) { described_class.new(data, shape).text }

          it('gives the text') { expect(text).to eq(want) }
        end
      end
    end
  end
end
