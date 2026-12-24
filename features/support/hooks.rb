# frozen_string_literal: true

require 'English'
require_relative 'home'
require_relative 'nest'

module Hooks
end

World(Home)

Before do
  fresh_home
end

Before('@gem') do
  Nest.gem!
end

Before('@npm') do
  Nest.both!
end

Before('not @gem and not @npm') do
  Nest.npm!
end

After do
  FileUtils.chmod_R('u+rwx', home)
  FileUtils.remove_entry(home)
end
