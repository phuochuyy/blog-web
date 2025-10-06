class TestCategoriesController < ApplicationController
  def index
    @categories = Category.limit(10)
    render plain: "Categories: " + @categories.map(&:name).join(", ")
  end
end
