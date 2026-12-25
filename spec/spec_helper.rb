require 'simplecov'
SimpleCov.start
require 'stringio'
require_relative '../lib/eli'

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
