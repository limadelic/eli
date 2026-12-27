require 'simplecov'
SimpleCov.start
require 'stringio'
require 'rr'
require_relative '../lib/eli'

RSpec.configure do |config|
  config.mock_with :rr
  config.include RR::DSL
  config.before { stub(Dir).home { '/nowhere' } }
end

module Capture
  def swap(streams)
    kept = [$stdout, $stderr]
    $stdout, $stderr = streams
    yield
  ensure
    $stdout, $stderr = kept
  end
end

module Spots
  def spots(source, file = nil)
    inspect_source(source, file).map { |o| [o.line, o.column, o.column_length] }
  end
end
