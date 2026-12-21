require 'rails_helper'
require Rails.root.join('db/migrate/20261210130727_enable_last_message_sort_for_existing_cloud_accounts')

RSpec.describe EnableLastMessageSortForExistingCloudAccounts do
  let(:account) { create(:account) }

  before { account.disable_features!(:last_message_sort) }

  it 'keeps last-message sorting off until a self-hosted account has been backfilled' do
    create(:installation_config, name: 'DEPLOYMENT_ENV', value: 'self-hosted')
    allow(ChatwootApp).to receive(:chatwoot_cloud?).and_return(true)

    described_class.new.up

    expect(account.reload).not_to be_feature_enabled(:last_message_sort)
  end

  it 'enables last-message sorting for existing Cloud accounts without changing other features' do
    create(:installation_config, name: 'DEPLOYMENT_ENV', value: 'cloud')
    account.enable_features!(:api_and_webhooks)
    original_features = account.enabled_features

    described_class.new.up

    expect(account.reload.enabled_features).to eq(original_features.merge('last_message_sort' => true))
  end
end
