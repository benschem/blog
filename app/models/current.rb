# frozen_string_literal: true

# The current session and user
#
# A globally accessible Current object that's isolated per thread,
# visible for the current request or job only, and then reset.
#
# It can be used anywhere in the app like so:
#
#   Current.session
#   Current.user
class Current < ActiveSupport::CurrentAttributes
  attribute :session
  delegate :user, to: :session, allow_nil: true
end
