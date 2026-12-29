require_relative '../../../support/port_cop'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port cop'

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
            'expand_path tilde dir' =>
              ["File.expand_path('x', '~')", 'File.expand_path'],
            'Pathname tilde' =>
              [
                "Pathname.new('~/x').expand_path",
                "Pathname.new('~/x').expand_path"
              ],
            'Pathname call tilde' =>
              ["Pathname('~').expand_path", "Pathname('~').expand_path"]
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'home accepts with no Adapters' do
          {
            'expand_path plain' => 'File.expand_path(x)',
            'expand_path absolute' => "File.expand_path('/tmp')",
            'Etc nprocessors' => 'Etc.nprocessors',
            'string' => "'Dir.home'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
