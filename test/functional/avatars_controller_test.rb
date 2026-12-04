require_relative '../test_helper'

module RedmicaS3
  class AvatarsControllerTest < Redmine::ControllerTest
    tests ::AvatarsController

    setup do
      User.current = User.find(2)
      @user = User.find(2)
      assert @user.update_avatar(Rack::Test::UploadedFile.new(file_fixture('png.png'), 'image/png'))
      User.current = nil
    end

    test 'show' do
      with_settings login_required: '0' do
        get(:show, params: {user_id: @user.id, avatar_key: @user.avatar_key, size: 48})
      end
      assert_response :success
      assert_equal 'image/png', @response.media_type
      assert_match %r{\Ainline}, @response.headers['Content-Disposition']
      assert_equal "max-age=#{1.day.to_i}, private", @response.headers['Cache-Control']
    end
  end
end
