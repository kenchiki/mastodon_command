require "spec_helper"

RSpec.describe MastodonCommand::StatusesControllerPatch do
  subject(:controller) { Class.new { prepend MastodonCommand::StatusesControllerPatch }.new }

  describe "#create" do
    subject(:create) { controller.create }

    let(:post_service) { double("PostStatusService", call: :posted_status) }

    before do
      allow(controller).to receive_messages(
        status_params: status_params,
        current_user: double("User", account: :account),
        quote_approval_policy: nil,
        doorkeeper_token: double("Token", application: nil),
        request: double("Request", headers: {}),
        serializer_for_status: :status_serializer,
        render: nil
      )

      fortune = MastodonCommand::RandomConverter.new("#おみくじ", ["大吉"])
      allow(MastodonCommand).to receive(:convert_toot) do |text|
        fortune.match(text) ? fortune.convert(text) : text
      end

      stub_const("PostStatusService", Class.new)
      stub_const("PostStatusService::UnexpectedMentionsError", Class.new(StandardError))
      allow(PostStatusService).to receive(:new).and_return(post_service)
    end

    context "本文に「#おみくじ」がある場合" do
      let(:status_params) { { status: "今日の運勢\n#おみくじ" } }

      it "おみくじの結果を追記した本文をMastodonに渡す" do
        create

        expect(post_service).to have_received(:call)
          .with(:account, hash_including(text: "今日の運勢\n#おみくじ\nあなたの運勢は「大吉」です"))
      end
    end

    context "メディアのみの投稿の場合" do
      let(:status_params) { { media_ids: ["42"] } }

      it "本文なしでMastodonに渡す" do
        create

        expect(post_service).to have_received(:call)
          .with(:account, hash_including(text: nil, media_ids: ["42"]))
      end
    end
  end
end
