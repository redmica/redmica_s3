require_relative '../../../../test_helper'

module RedmicaS3
  class PdfTest < ActiveSupport::TestCase
    setup do
      User.current = User.find(1)
    end

    test 'write_formatted_cell should embed attachment images' do
      attachment = create_attachment('image.png', file_fixture('png.png').binread)

      pdf = Redmine::Export::PDF::ITCPDF.new('en')
      pdf.add_page
      pdf.RDMwriteFormattedCell(190, 5, '', '', '<img src="image.png">', [attachment])
      assert_include '/Subtype /Image', pdf.output.b
    end

    test 'write_formatted_cell should embed attachment thumbnails' do
      skip unless Redmine::Thumbnail.convert_available?

      attachment = create_attachment('image.png', file_fixture('png.png').binread)

      pdf = Redmine::Export::PDF::ITCPDF.new('en')
      pdf.add_page
      pdf.RDMwriteFormattedCell(190, 5, '', '', %(<img src="/attachments/thumbnail/#{attachment.id}/100">), [attachment])
      assert_include '/Subtype /Image', pdf.output.b
    end

    test 'write_formatted_cell should not embed attachments whose content is not an image' do
      ps = file_fixture('hello.ps').binread
      attachments = %w(image.jpg hello.ps).map {|filename| create_attachment(filename, ps)}
      html = %(<img src="image.jpg"><img src="/attachments/download/#{attachments.last.id}/hello.ps">)

      MiniMagick::Image.expects(:open).never
      pdf = Redmine::Export::PDF::ITCPDF.new('en')
      pdf.add_page
      pdf.RDMwriteFormattedCell(190, 5, '', '', html, attachments)
      assert_not_include '/Subtype /Image', pdf.output.b
    end

    private

    def create_attachment(filename, content)
      Attachment.create!(
        container: Issue.find(1),
        author: User.find(1),
        file: Rack::Test::UploadedFile.new(StringIO.new(content), original_filename: filename)
      )
    end
  end
end
