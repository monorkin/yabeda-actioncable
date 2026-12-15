# frozen_string_literal: true

require "test_helper"

class Yabeda::ActionCable::ChannelConcernTest < ActionCable::Channel::TestCase
  class TestChannel < ActionCable::Channel::Base
    include Yabeda::ActionCable::ChannelConcern
  end

  def setup
    Yabeda::ActionCable.reset!
  end

  tests TestChannel

  def test_mixin_opens_stream_on_subscribe
    subscribe
    assert subscription.confirmed?
    assert_has_stream Yabeda::ActionCable.config.stream_name
  end

  def test_mixin_uses_single_pubsub_subscription_when_coax_is_enabled
    fake_coax = Module.new do
      def self.configuration
        Struct.new(:enabled).new(true)
      end

      def self.stats
        { active_connections: 42 }
      end
    end

    Object.const_set(:Coax, fake_coax)
    subscribe
    assert subscription.confirmed?
    assert_no_streams

    collected = Queue.new
    Yabeda::ActionCable.stub(:collect_measurment, ->(payload) { collected << payload }) do
      ActionCable.server.pubsub.broadcast(
        Yabeda::ActionCable.stream_name,
        ActiveSupport::JSON.encode(sent_at: 123.45)
      )
      refute_nil collected.pop(timeout: 2)
    end
  ensure
    Yabeda::ActionCable.reset!
    Object.send(:remove_const, :Coax) if Object.const_defined?(:Coax)
  end
end
