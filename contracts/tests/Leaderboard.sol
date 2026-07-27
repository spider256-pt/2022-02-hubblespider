// SPDX-License-Identifier: BUSL-1.1

pragma solidity ^0.8.9;

import {IClearingHouse, IMarginAccount, IAMM, IHubbleViewer} from "../Interfaces.sol";

contract Leaderboard {
    IClearingHouse public immutable clearingHouse;
    IMarginAccount public immutable marginAccount;
    IHubbleViewer public immutable hubbleViewer;

    constructor(IHubbleViewer _hubbleViewer) {
        clearingHouse = _hubbleViewer.clearingHouse();
        marginAccount = _hubbleViewer.marginAccount();
        hubbleViewer = _hubbleViewer;
    }

    function leaderboard(address[] calldata traders)
        external
        view
        returns (int256[] memory makerMargins, int256[] memory takerMargins)
    {
        uint256 numTraders = traders.length;
        makerMargins = new int256[](numTraders);
        takerMargins = new int256[](numTraders);
        uint256 l = clearingHouse.getAmmsLength();

        // local vars
        IAMM amm;
        address trader;
        uint256 dToken;
        int256 margin;
        int256 unrealizedPnl;
        int256 takerFundingPayment;
        int256 makerFundingPayment;
        bool isMaker;
        bool isTaker;

        // loop over traders and amms
        for (uint256 i = 0; i < numTraders; i++) {
            trader = traders[i];
            for (uint256 j = 0; j < l; j++) {
                amm = clearingHouse.amms(j);
                (takerFundingPayment, makerFundingPayment,,) = amm.getPendingFundingPayment(trader);

                // maker
                (,, dToken,,,,) = amm.makers(trader);
                if (dToken > 0) {
                    isMaker = true;
                    (,, unrealizedPnl) = hubbleViewer.getMakerPositionAndUnrealizedPnl(trader, j);
                    makerMargins[i] += (unrealizedPnl - makerFundingPayment);
                }

                // taker. using dToken to save a variable
                (dToken, unrealizedPnl) = amm.getTakerNotionalPositionAndUnrealizedPnl(trader);
                if (dToken > 0) {
                    isTaker = true;
                    takerMargins[i] += (unrealizedPnl - takerFundingPayment);
                }
            }

            margin = marginAccount.getSpotCollateralValue(trader);
            if (isMaker) {
                makerMargins[i] += margin;
                isMaker = false;
            }

            if (isTaker) {
                takerMargins[i] += margin;
                isTaker = false;
            }
        }
    }
}
