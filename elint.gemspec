Gem::Specification.new do |spec|
  spec.name = 'elint'
  spec.version = '0.1.2'
  spec.summary = 'Lints CLAUDE files, skills, agents, patterns and PR branches'
  spec.authors = ['limadelic']
  spec.homepage = 'https://github.com/limadelic/eli'
  spec.files = Dir.glob('lib/**/*.{rb,yml}', base: __dir__) + ['bin/eli']
  spec.files += ['CHANGELOG.md', 'README.md', 'rubocop.yml']
  spec.files += Dir.glob('checks/**/*.rb', base: __dir__)
  spec.bindir = 'bin'
  spec.executables = ['eli']
  spec.required_ruby_version = '>= 3.3'
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.metadata['source_code_uri'] = 'https://github.com/limadelic/eli'
  spec.add_development_dependency 'rr'
end
