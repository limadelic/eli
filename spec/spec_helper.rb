require 'simplecov'
SimpleCov.start
require 'stringio'
require 'tmpdir'
require 'rr'
require_relative '../lib/eli'

RSpec.configure do |config|
  config.mock_with :rr
  config.include RR::DSL
  config.around do |example|
    was = ENV.fetch('HOME', nil)
    Dir.mktmpdir do |home|
      ENV['HOME'] = home
      example.run
    ensure
      ENV['HOME'] = was
    end
  end
end

module Capture
  def run_in(dir, args)
    out, err = streams = Array.new(2) { StringIO.new }
    code = Dir.chdir(dir) { swap(streams) { Eli::CLI.new(args).run } }
    [code, out.string, err.string]
  end

  def swap(streams)
    kept = [$stdout, $stderr]
    $stdout, $stderr = streams
    yield
  ensure
    $stdout, $stderr = kept
  end
end
