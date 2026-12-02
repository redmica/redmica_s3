require_relative '../test_helper'

module RedmicaS3
  class AttachmentTest < ActiveSupport::TestCase
    test 'markdownized_preview_content should read the file in the format of its filename' do
      skip unless Redmine::Markdownizer.available?

      attachment = Attachment.create!(
        container: Issue.find(1),
        file: Rack::Test::UploadedFile.new(
          StringIO.new(file_fixture('docx.docx').binread),
          original_filename: 'docx.txt'
        ),
        author: User.find(1)
      )
      attachment.update!(filename: 'docx.docx')

      assert_match /This is a docx file\./, attachment.markdownized_preview_content
    end
  end
end
