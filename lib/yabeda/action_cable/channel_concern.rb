# frozen_string_literal: true

module Yabeda
  module ActionCable
    # :nodoc:
    module ChannelConcern
      extend ActiveSupport::Concern

      included do
        after_subscribe do
          if Yabeda::ActionCable.coax_enabled?
            Yabeda::ActionCable.ensure_pubsub_subscription!
          else
            stream_from(
              Yabeda::ActionCable.stream_name,
              proc do |json|
                payload = json.is_a?(String) ? ActiveSupport::JSON.decode(json) : json
                Yabeda::ActionCable.collect_measurment(payload)
              end
            )
          end
        end
      end
    end
  end
end
