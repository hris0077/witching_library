
Rails.application.config.after_initialize do
  Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/subscribers"))
  # AuditSubscriber will now be safely autoloaded

  Rails.event.subscribe(WelcomeEmailSubscriber.new) { |event| event[:name] == "user.created" }
  Rails.event.subscribe(AuditSubscriber.new) { |event| event[:name].start_with?("user.") }
  # Rails.event.subscribe(GraphSubscriber.new) { |event| event[:name].start_with?("graph.") }
end

# or
# require Rails.root.join('app', 'subscribers', 'audit_subscriber')
# Rails.event.subscribe(AuditSubscriber.new)
