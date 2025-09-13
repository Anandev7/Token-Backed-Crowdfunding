module MyModule::TokenCrowdfunding {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    
    /// Struct representing a token-backed crowdfunding campaign
    struct Campaign has store, key {
        creator: address,
        total_raised: u64,
        funding_goal: u64,
        is_active: bool,
        backers_count: u64,
    }
    
    /// Initialize a new crowdfunding campaign with a funding goal
    public fun launch_campaign(creator: &signer, funding_goal: u64) {
        let creator_addr = signer::address_of(creator);
        assert!(!exists<Campaign>(creator_addr), 1);
        
        let campaign = Campaign {
            creator: creator_addr,
            total_raised: 0,
            funding_goal,
            is_active: true,
            backers_count: 0,
        };
        move_to(creator, campaign);
    }
    
    /// Back a campaign by contributing tokens
    public fun back_campaign(backer: &signer, campaign_address: address, amount: u64) acquires Campaign {
        let campaign = borrow_global_mut<Campaign>(campaign_address);
        assert!(campaign.is_active, 2);
        assert!(amount > 0, 3);
        
        // Transfer tokens from backer to campaign creator
        let tokens = coin::withdraw<AptosCoin>(backer, amount);
        coin::deposit<AptosCoin>(campaign_address, tokens);
        
        // Update campaign statistics
        campaign.total_raised = campaign.total_raised + amount;
        campaign.backers_count = campaign.backers_count + 1;
        
        // Check if funding goal is reached
        if (campaign.total_raised >= campaign.funding_goal) {
            campaign.is_active = false;
        };
    }
}