module Eli
  module Config
    RSpec.describe Disk do
      describe '.append' do
        def append(line)
          mock(File).write('dsl.txt', line, mode: 'a')
          described_class.append('dsl.txt', "b\n")
        end

        context 'with a file that ends with a newline' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { "a\n" }
          end

          it('adds the line after it') { append("b\n") }
        end

        context 'with a file that does not end with a newline' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { 'a' }
          end

          it('starts a new line before the line') { append("\nb\n") }
        end

        context 'with an empty file' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { '' }
          end

          it('adds the line with no blank line before it') { append("b\n") }
        end

        context 'with no file' do
          before { stub(File).file?('dsl.txt') { false } }

          it('adds the line to a new file') { append("b\n") }
        end
      end
    end
  end
end
