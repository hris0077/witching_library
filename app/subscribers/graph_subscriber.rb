class GraphSubscriber
  include DomainEvent::Subscriber

  handles_event "graph.*"

  def emit(event)
    payload = event[:payload]

    p "---> Graph created ##{event.inspect}"
    Rails.logger.info(event)
    GraphEvent.create!(
      thread_id: payload[:thread_id],
      step: GraphEvent.next_step(payload[:thread_id]),
      name: event[:name].delete_prefix("graph."),
      node: payload[:node],
      data: payload.except(:thread_id, :node)
    )
  end
end
