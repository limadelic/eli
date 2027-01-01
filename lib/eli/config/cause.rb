module Eli
  module Config
    module Cause
      CAUSE = {
        nil => 'check its permissions',
        Errno.const_get(:ELOOP).new.errno => 'its link is dead',
        Errno.const_get(:ENAMETOOLONG).new.errno =>
          'it has a name too long for a file',
        Errno.const_get(:EACCES).new.errno => 'check its permissions',
        Errno.const_get(:EPERM).new.errno => 'check its permissions'
      }.freeze

      def self.of(errno) = CAUSE.fetch(errno, 'check the disk')
    end
  end
end
