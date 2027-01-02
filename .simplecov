SimpleCov.enable_coverage :branch
SimpleCov.coverage_dir ENV['SIMPLECOV_DIR'] || 'coverage'
SimpleCov.cover 'lib/**/*.rb'
