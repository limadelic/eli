require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'home' }

        context 'home finds with no Adapters' do
          {
            'Dir home' => ['Dir.home', 'Dir.home'],
            'Dir pwd' => ['Dir.pwd', 'Dir.pwd'],
            'Dir getwd' => ['Dir.getwd', 'Dir.getwd'],
            'Dir chdir' => ['Dir.chdir(x)', 'Dir.chdir'],
            'Etc getlogin' => ['Etc.getlogin', 'Etc.getlogin'],
            'Etc getpwuid' => ['Etc.getpwuid(x)', 'Etc.getpwuid'],
            'Pathname pwd' => ['Pathname.pwd', 'Pathname.pwd'],
            'expand_path with tilde' =>
              ["File.expand_path('~/x')", 'File.expand_path'],
            'expand_path plain no base' =>
              ['File.expand_path(x)', 'File.expand_path'],
            'expand_path absolute no base' =>
              ["File.expand_path('/tmp')", 'File.expand_path'],
            'expand_path variable with base' =>
              ['File.expand_path(x, base)', 'File.expand_path'],
            'expand_path call with base' =>
              ['File.expand_path(path_for(x), base)', 'File.expand_path'],
            'expand_path interpolation with base' =>
              ['File.expand_path("#{x}/y", base)', 'File.expand_path'],
            'expand_path tilde with base' =>
              ["File.expand_path('~/x', base)", 'File.expand_path'],
            'expand_path tilde dir' =>
              ["File.expand_path('x', '~')", 'File.expand_path'],
            'expand_path tilde path base' =>
              ["File.expand_path('x', '~/y')", 'File.expand_path'],
            'expand_path absolute with base' =>
              ["File.expand_path('/tmp', base)", 'File.expand_path'],
            'Pathname tilde dir' =>
              [
                "Pathname.new('x').expand_path('~')",
                "Pathname.new('x').expand_path"
              ],
            'Pathname tilde' =>
              [
                "Pathname.new('~/x').expand_path",
                "Pathname.new('~/x').expand_path"
              ],
            'Pathname call tilde' =>
              ["Pathname('~').expand_path", "Pathname('~').expand_path"],
            'Pathname plain no base' =>
              ['Pathname.new(x).expand_path', 'Pathname.new(x).expand_path'],
            'Pathname variable with base' =>
              [
                'Pathname.new(x).expand_path(base)',
                'Pathname.new(x).expand_path'
              ],
            'Pathname call variable with base' =>
              ['Pathname(x).expand_path(base)', 'Pathname(x).expand_path'],
            'variable expand_path' =>
              ['path.expand_path', 'path.expand_path'],
            'variable expand_path with base' =>
              ['path.expand_path(base)', 'path.expand_path']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'home accepts with no Adapters' do
          {
            'expand_path plain text with base' =>
              "File.expand_path('pr.yml', __dir__)",
            'expand_path fixed letters with base' =>
              'File.expand_path("lib/#{x}", __dir__)',
            'Pathname plain text with base' =>
              "Pathname.new('pr.yml').expand_path(__dir__)",
            'Pathname call plain text with base' =>
              "Pathname('pr.yml').expand_path(__dir__)",
            'Etc nprocessors' => 'Etc.nprocessors',
            'string' => "'Dir.home'",
            'bare expand_path in a method' => 'def x; expand_path(y); end',
            'bare expand_path in a class with a superclass' =>
              'class A < B; def x; expand_path(y); end; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
