# frozen_string_literal: true

module Readme
  TAG = '@local:sample'
  SAMPLE = /^branches:.*?(?=^```)/m

  def self.install(home, tags)
    return unless tags.include?(TAG)

    text = File.read(File.expand_path('../../README.md', __dir__))[SAMPLE]
    File.write(File.join(home, '.claude', 'skills', '.eli.yml'), text)
  end
end
