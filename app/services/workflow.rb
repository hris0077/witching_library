class Workflow
  START = :__start__
  FINISH   = :__end__

  attr_reader :nodes, :routers, :allowed

  def initialize
    @nodes = {}
    @routers = {}
    @allowed = {}
  end

  def add_node(name, klass)
    @nodes[name] = klass.new(name: name)
  end

  def add_conditional_edge(from, router, allowed)
    @routers[from] = router
    @allowed[from] = allowed
  end

  def add_edge(from, to)
    add_conditional_edge(from, ->(_) { to }, [ to ])
  end

  def compile
    validate!
    Graph::CompiledGraph.new(
      nodes: @nodes,
      routers: @routers,
      allowed: @allowed,
      # checkpointer: Graph::MemorySaver.new
      checkpointer: Graph::DatabaseSaver.new
    )
  end

  private
  def validate!
    true
  end
end
