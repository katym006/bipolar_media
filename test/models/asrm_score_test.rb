require "test_helper"

class AsrmScoreTest < ActiveSupport::TestCase
  test "sums indexed options and rejects invalid packets" do
    assert_equal 0, AsrmScore.call([ 0, 0, 0, 0, 0 ])
    assert_equal 6, AsrmScore.call([ 1, 0, 2, 0, 3 ])
    assert_equal 20, AsrmScore.call([ 4, 4, 4, 4, 4 ])
    assert_nil AsrmScore.call([ 0, 1, 2, 3 ])
    assert_nil AsrmScore.call([ 0, 1, 2, 3, 5 ])
    assert_nil AsrmScore.call([ 0, 1, 2, 3, "4" ])
  end
end
