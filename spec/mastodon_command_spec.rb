require "spec_helper"

RSpec.describe MastodonCommand do
  it "バージョン番号が定義されている" do
    expect(MastodonCommand::VERSION).not_to be nil
  end
end
