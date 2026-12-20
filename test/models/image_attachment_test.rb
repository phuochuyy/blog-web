require "test_helper"

class ImageAttachmentTest < ActiveSupport::TestCase
  setup do
    @blob = ActiveStorage::Blob.create_and_upload!(
      io: file_fixture("books.jpg").open, filename: "books.jpg", content_type: "image/jpeg"
    )
  end

  test "resizes an uploaded image into a variant" do
    variant = @blob.variant(resize_to_limit: [ 100, 100 ]).processed
    image = MiniMagick::Image.read(variant.download)

    assert_equal [ 100, 75 ], image.dimensions
  end

  test "reads the width and height of an uploaded image" do
    @blob.analyze

    assert_equal 400, @blob.metadata[:width]
    assert_equal 300, @blob.metadata[:height]
  end
end
