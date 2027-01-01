# frozen_string_literal: true

return unless ENV.key?('COVERAGE')

require 'securerandom'
require 'simplecov'

module Cover
  ROOT = File.expand_path('../..', __dir__)
  LIB = File.join(ROOT, 'lib')
  GEM = %r{\A.*/gems/elint-[^/]+/lib/}

  def result(**)
    super.transform_keys { |path| path.sub(GEM, "#{LIB}/") }
  end
end

Coverage.singleton_class.prepend(Cover)

SimpleCov.root(Cover::ROOT)
SimpleCov.coverage_dir("coverage/parts/#{SecureRandom.hex(8)}")
SimpleCov.command_name("eli-#{SecureRandom.hex(8)}")
SimpleCov.enable_coverage :branch
SimpleCov.finalize_merge(false)
SimpleCov.print_errors(false)
SimpleCov.start
