module Usage
  class ConsumeWidget
    class LimitExceeded < StandardError; end

    def self.call(subscription)
      raise LimitExceeded, "Widget limit reached" unless subscription.any_purchased_widgets_remaining?
      true
    end
  end
end
