class TestTagsController < ApplicationController
  def index
    @tags = Tag.limit(10)
    render plain: "Tags: " + @tags.map(&:name).join(", ")
  end
end
