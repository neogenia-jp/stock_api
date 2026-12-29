require 'test_helper'

class InheritanceControllerTest < ActionDispatch::IntegrationTest
  test 'パラメータなしの場合は 400 を返す' do
    get '/inheritance'

    assert_response :bad_request
  end

  test 'codes がない場合は 400 を返す' do
    get '/inheritance', params: { date: '2021-10-01' }

    assert_response :bad_request
    assert_match 'codes', response.body
  end

  test 'date がない場合は 400 を返す' do
    post '/inheritance', params: { codes: '1301' }

    assert_response :bad_request
    assert_match 'date', response.body
  end

  test 'date が日付として解釈できない場合は 400 を返す' do
    get '/inheritance', params: { codes: '1301', date: 'abc' }

    assert_response :bad_request
    assert_match 'invalid date', response.body
  end
end
