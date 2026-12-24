require 'bundler/gem_tasks'
require 'rspec/core/rake_task'

RSpec::Core::RakeTask.new(:spec)

desc 'Run rubocop'
task :cop do
  sh 'rubocop'
end

desc 'Run cucumber features on ruby'
task :features do
  sh 'ELI=ruby bundle exec cucumber -p ruby'
end

task default: [:spec, :cop, :features]
