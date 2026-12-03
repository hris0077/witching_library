module Rag
  module Tools
    class BookSearchAnswer < OpenAI::BaseModel
      required :answer, String
      required :sources_used, OpenAI::ArrayOf[Integer]  # book ids
    end
  end
end
