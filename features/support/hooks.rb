# frozen_string_literal: true

require 'English'
require_relative 'home'
require_relative 'nest'

module Hooks
end

World(Home)

BeforeAll do
  Nest.nest
end

Before do
  fresh_home
end

Before('@npm') do
  Nest.npm_second
end

After do
  FileUtils.chmod_R('u+rwx', home)
  FileUtils.remove_entry(home)
end
