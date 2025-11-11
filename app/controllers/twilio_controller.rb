class TwilioController < ApplicationController
  skip_before_action :verify_authenticity_token

  def call
    message = params[:message].presence || "Hello, this is a test call."
    audio_url = params[:audio_url].presence

    response = Twilio::TwiML::VoiceResponse.new
    if audio_url.present?
      response.play(url: audio_url)
    else
      response.say(message: message, voice: 'alice')
    end

    render xml: response.to_s
  end

  def status_callback
    sid = params['CallSid']
    log = CallLog.find_by(sid: sid)
    if log
      log.update(status: params['CallStatus'], duration: params['CallDuration'])
      log.phone_number.update(status: params['CallStatus'])
    end
    head :ok
  end
end
