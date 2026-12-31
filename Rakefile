require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

desc 'Run rubocop'
task :check do
  sh 'bundle exec rubocop --fail-level R'
end

desc 'Run cucumber features'
task :features do
  sh 'bundle exec cucumber'
end

desc 'Join specs and cukes into one coverage number'
task :join do
  require 'simplecov'
  SimpleCov.root(Dir.pwd)
  SimpleCov.formatters = [
    SimpleCov::Formatter::HTMLFormatter,
    SimpleCov::Formatter::JSONFormatter
  ]
  SimpleCov.add_filter { |file| !file.filename.start_with?("#{Dir.pwd}/lib/") }
  SimpleCov.collate(Dir.glob('coverage/**/.resultset.json'))
  puts "coverage #{SimpleCov.result.covered_percent.round(2)}% lines"
end

desc 'Specs and cukes as one coverage number'
task :cover do
  FileUtils.rm_rf(['coverage/parts', 'coverage/.resultset.json'])
  sh 'bundle exec rspec'
  sh({ 'COVERAGE' => '1' }, 'bundle exec cucumber')
  Rake::Task[:join].invoke
end

task default: [:spec, :check, :features]
