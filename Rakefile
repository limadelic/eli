require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

desc 'Run rubocop'
task :cop do
  sh 'rubocop'
end

desc 'Run cucumber features'
task :features do
  sh 'bundle exec cucumber'
end

task default: [:spec, :cop, :features]
