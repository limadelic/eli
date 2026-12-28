require 'simplecov'
SimpleCov.start
require 'stringio'
require 'rr'
require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../lib/eli'

RSpec.configure do |config|
  config.mock_with :rr
  config.include RR::DSL
  config.include RuboCop::RSpec::ExpectOffense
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
