require 'rails_helper'

RSpec.describe Ai::RetryPolicy do
  it 'retries on transitient errors' do
    attempts = 0
    result = described_class.execute(delay_method: ->(seconds) { }) do
      attempts += 1
      raise Ai::Error::TransientError if attempts < 3
      "success"
    end

    expect(result).to eq("success")
    expect(attempts).to eq(3)
  end

  it 'gives up after max attempts' do
    attempts = 0

    expect {
      described_class.execute(delay_method: ->(seconds) { }) do
        attempts += 1
        raise Ai::Error::TransientError
      end
     }.to raise_error(Ai::Error::TransientError)
    expect(attempts).to eq(3)
  end
end
