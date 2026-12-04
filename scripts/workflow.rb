def ask_human(payload)
  puts "HUMAN REVIEW NEEDED: #{payload}"

  decision = nil
  until %i[approve rewrite reject].include?(decision) do
    puts "Approve? (approve/rewrite/reject)"
    decision = gets.strip.downcase.to_sym
  end
  # gets.strip.downcase == "y"

  if decision == :rewrite
    puts "Write a short reason:"
    reason = gets.strip
  end

  { decision: decision, reason: reason }
end

w = Workflow.new
w.add_node(:retriever, Graph::Retriever)
w.add_node(:grader, Graph::Grader)
w.add_node(:writer, Graph::Writer)
w.add_node(:human_review, Graph::HumanReview)

w.add_edge(Workflow::START, :retriever)
w.add_edge(:retriever, :writer)
w.add_edge(:writer, :grader)
# w.add_edge(:answer, Workflow::FINISH)
w.add_conditional_edge(
  :grader,
  ->(state) { state.human_decision == :rewrite || state.evaluation <= 7 ? :human_review : Workflow::FINISH },
  [ :human_review, Workflow::FINISH ]
)

w.add_conditional_edge(:human_review, ->(state) {
  case state.human_decision
  when :approve then Workflow::FINISH
  when :rewrite then :writer
  when :reject  then Workflow::FINISH
  end
 }, [ :writer, Workflow::FINISH ])

compiled_graph = w.compile
pp compiled_graph.inspect
result = compiled_graph.run(Graph::State.new, thread_id: "book-42")

while result.is_a?(Graph::Result::Paused)
  puts "Result #{result.inspect}"
  answer = ask_human(result.payload)
  result = compiled_graph.run(nil, thread_id: result.thread_id, answer: answer)
end

puts "Final state #{result.state.inspect}"
