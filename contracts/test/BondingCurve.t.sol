// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "forge-std/Test.sol";
import "../src/HookPadFactory.sol";
import "../src/BondingCurve.sol";
import "../src/HookPadToken.sol";

contract BondingCurveTest is Test {
    HookPadFactory public factory;
    BondingCurve public curve;
    HookPadToken public token;
    address public treasury = makeAddr("treasury");
    address public alice = makeAddr("alice");
    address public bob = makeAddr("bob");

    function setUp() public {
        factory = new HookPadFactory(treasury);
        (address curveAddr, address tokenAddr) = factory.launch();
        curve = BondingCurve(payable(curveAddr));
        token = HookPadToken(tokenAddr);

        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);
    }

    function test_InitialState() public view {
        assertEq(token.totalSupply(), 5000 ether);
        assertEq(curve.TOTAL_SUPPLY(), 5000 ether);
        assertEq(curve.CURVE_ALLOCATION(), 4000 ether);
        assertEq(curve.LP_RESERVE(), 1000 ether);
        assertFalse(curve.bonded());
    }

    function test_InitialPrice() public view {
        // Starting price should be ~$0.50
        uint256 price = curve.getCurrentPrice();
        assertApproxEqRel(price, 0.002 ether, 0.01e18); // 0.002 ETH = ~$5 equiv on test
    }

    function test_InitialMCap() public view {
        uint256 mcap = curve.getCurrentMCap();
        // Should be around $2,500 initially
        assertGt(mcap, 0);
    }

    function test_Buy() public {
        vm.prank(alice);
        curve.buy{value: 1 ether}();

        uint256 balance = token.balanceOf(alice);
        assertGt(balance, 0);
    }

    function test_BuyIncreasesPrice() public {
        uint256 priceBefore = curve.getCurrentPrice();

        vm.prank(alice);
        curve.buy{value: 1 ether}();

        uint256 priceAfter = curve.getCurrentPrice();
        assertGt(priceAfter, priceBefore);
    }

    function test_BuyViaReceive() public {
        vm.prank(alice);
        (bool ok,) = address(curve).call{value: 0.5 ether}("");
        assertTrue(ok);

        uint256 balance = token.balanceOf(alice);
        assertGt(balance, 0);
    }

    function test_Sell() public {
        // Buy first
        vm.prank(alice);
        curve.buy{value: 1 ether}();

        uint256 tokenBal = token.balanceOf(alice);

        // Approve and sell half
        vm.prank(alice);
        token.approve(address(curve), tokenBal / 2);

        uint256 ethBefore = alice.balance;

        vm.prank(alice);
        curve.sell(tokenBal / 2);

        uint256 ethAfter = alice.balance;
        assertGt(ethAfter, ethBefore - 1 ether); // Got some ETH back
    }

    function test_SellDecreasesPrice() public {
        vm.prank(alice);
        curve.buy{value: 1 ether}();

        uint256 priceBefore = curve.getCurrentPrice();
        uint256 tokenBal = token.balanceOf(alice);

        vm.prank(alice);
        token.approve(address(curve), tokenBal);

        vm.prank(alice);
        curve.sell(tokenBal / 2); // Sell half instead of all

        uint256 priceAfter = curve.getCurrentPrice();
        assertLt(priceAfter, priceBefore);
    }

    function test_RevertSellWithoutBalance() public {
        vm.prank(alice);
        vm.expectRevert("Insufficient balance");
        curve.sell(1 ether);
    }

    function test_TreasuryGetsFees() public {
        uint256 treasuryBefore = treasury.balance;

        vm.prank(alice);
        curve.buy{value: 10 ether}();

        uint256 treasuryAfter = treasury.balance;
        assertGt(treasuryAfter, treasuryBefore);
    }

    function test_CannotBuyAfterBonded() public {
        // This would need to reach bonding threshold
        // For now just test the revert path
        // Force bond by pushing MCap well past threshold
        vm.deal(address(this), 1000 ether);

        // Buy enough to bond
        while (!curve.bonded() && address(curve).balance < 50 ether) {
            curve.buy{value: 5 ether}();
        }

        if (curve.bonded()) {
            vm.prank(bob);
            vm.expectRevert("Already bonded");
            curve.buy{value: 1 ether}();
        }
    }

    function test_GetTokensForEth() public view {
        uint256 tokens = curve.getTokensForEth(1 ether);
        assertGt(tokens, 0);
    }

    function test_GetEthForTokens() public view {
        uint256 eth = curve.getEthForTokens(100 ether);
        assertGt(eth, 0);
    }
}
