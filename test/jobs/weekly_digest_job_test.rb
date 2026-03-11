# frozen_string_literal: true

require "test_helper"

class WeeklyDigestJobTest < ActiveJob::TestCase
  test "perform runs without error" do
    assert_nothing_raised do
      WeeklyDigestJob.perform_now
    end
  end

  test "perform_later enqueues job" do
    assert_enqueued_with(job: WeeklyDigestJob) do
      WeeklyDigestJob.perform_later
    end
  end

  test "job is in default queue" do
    assert_equal "default", WeeklyDigestJob.new.queue_name
  end
end
