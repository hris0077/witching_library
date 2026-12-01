class WelcomeEmailSubscriber
  include DomainEvent::Subscriber

  handles_event "user.created"

  def emit(event)
    UserMailer.with(user: User.find(event[:payload][:user_id])).welcome.deliver_later
  end
end
