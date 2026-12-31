import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampustrade/core/theme/app_theme.dart';
import 'package:kampustrade/core/utils/image_helper.dart';
import 'package:kampustrade/core/utils/scam_shield.dart';
import 'package:kampustrade/models/chat_model.dart';
import 'package:kampustrade/models/listing_model.dart';
import 'package:kampustrade/models/offer_model.dart';
import 'package:kampustrade/models/safety_models.dart';
import 'package:kampustrade/models/user_model.dart';
import 'package:kampustrade/providers/theme_provider.dart';
import 'package:kampustrade/screens/settings/about_screen.dart';
import 'package:kampustrade/widgets/center_action_nav_bar.dart';
import 'package:kampustrade/widgets/desktop_top_nav_bar.dart';
import 'package:kampustrade/widgets/kampustrade_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('AboutScreen displays KampusTrade v4.2 community mission info',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const AboutScreen()),
    );

    expect(find.text('KampusTrade'), findsOneWidget);
    expect(find.text('Version 4.2'), findsOneWidget);
    expect(find.byType(KampusTradeLogo), findsOneWidget);
    expect(find.text('Our Campus Mission'), findsOneWidget);
    expect(find.text('Zero-Commission Promise'), findsOneWidget);
    expect(find.text('Campus Anti-Scam Safety'), findsOneWidget);
    expect(find.text('Built by Students, for Campus'), findsOneWidget);
  });

  testWidgets('CenterActionNavBar switches tabs and triggers center Sell CTA',
      (WidgetTester tester) async {
    int activeTab = 0;
    bool sellTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: CenterActionNavBar(
              selectedIndex: activeTab,
              pendingOffersCount: 2,
              onTabSelected: (idx) => setState(() => activeTab = idx),
              onCenterActionTap: () => sellTapped = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('My Hub'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(activeTab, 1);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(sellTapped, isTrue);
  });

  testWidgets('DesktopTopNavBar renders nav links, badges, and Sell Item CTA',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    int activeTab = 0;
    bool sellTapped = false;
    bool chatsTapped = false;
    final searchCtrl = TextEditingController();
    addTearDown(searchCtrl.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            appBar: DesktopTopNavBar(
              selectedIndex: activeTab,
              onTabSelected: (idx) => setState(() => activeTab = idx),
              onSellTap: () => sellTapped = true,
              onChatsTap: () => chatsTapped = true,
              searchController: searchCtrl,
              onSearchChanged: (_) {},
              onSearchSubmitted: (_) {},
              onSearchCleared: () {},
              unreadChatsCount: 3,
              pendingOffersCount: 1,
              userName: 'Zikry Zuhairi',
            ),
            body: const SizedBox.expand(),
          ),
        ),
      ),
    );

    expect(find.text('KampusTrade'), findsOneWidget);
    expect(find.text('Sell Item'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('My Hub'));
    await tester.pumpAndSettle();
    expect(activeTab, 2);

    await tester.tap(find.text('Chats'));
    await tester.pumpAndSettle();
    expect(chatsTapped, isTrue);

    await tester.tap(find.text('Sell Item'));
    await tester.pumpAndSettle();
    expect(sellTapped, isTrue);
  });

  test('ThemeProvider persists dark mode and notifications preferences',
      () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await provider.loadPreferences();
    expect(provider.isDarkMode, isFalse);
    expect(provider.pushNotificationsEnabled, isTrue);

    await provider.toggleTheme(true);
    await provider.togglePushNotifications(false);

    final reloaded = ThemeProvider();
    await reloaded.loadPreferences();
    expect(reloaded.isDarkMode, isTrue);
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.pushNotificationsEnabled, isFalse);
  });

  test('Models serialize and handle multi-user unread and featured states', () {
    final user = UserModel(
      uid: 'u1',
      fullName: 'Zikry Zuhairi',
      email: 's76229@ocean.umt.edu.my',
      matricId: 'S76229',
      phone: '0123456789',
      totalEarned: 420,
      completedTrades: 14,
      savedListingIds: ['l1'],
    );
    final roundTrip = UserModel.fromMap(user.toMap(), 'u1');
    expect(roundTrip.fullName, 'Zikry Zuhairi');
    expect(roundTrip.totalEarned, 420);
    expect(roundTrip.completedTrades, 14);
    expect(roundTrip.savedListingIds, contains('l1'));

    final activeFeatured = ListingModel(
      id: 'l1',
      sellerId: 'u1',
      sellerName: 'Zikry',
      title: 'Logitech G304',
      description: 'Wireless mouse',
      category: 'Electronics',
      type: ListingType.goods,
      price: 85,
      isFeatured: true,
      featuredUntil: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now(),
    );
    expect(activeFeatured.isActivelyFeatured, isTrue);

    final expiredFeatured = ListingModel(
      id: 'l2',
      sellerId: 'u1',
      sellerName: 'Zikry',
      title: 'Old Ad',
      description: 'Expired',
      category: 'Books',
      type: ListingType.goods,
      price: 20,
      isFeatured: true,
      featuredUntil: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now(),
    );
    expect(expiredFeatured.isActivelyFeatured, isFalse);

    final room = ChatRoomModel(
      chatId: 'l1_u2_u1',
      listingId: 'l1',
      listingTitle: 'Logitech G304',
      listingPrice: 85,
      buyerId: 'u2',
      buyerName: 'Aina',
      sellerId: 'u1',
      sellerName: 'Zikry',
      participants: ['u2', 'u1'],
      unreadBy: ['u1'],
      updatedAt: DateTime.now(),
    );
    expect(room.peerNameFor('u2'), 'Zikry');
    expect(room.peerNameFor('u1'), 'Aina');
    expect(room.isUnreadFor('u1'), isTrue);
    expect(room.isUnreadFor('u2'), isFalse);
  });

  test('ImageHelper validates data URIs and network URLs', () {
    expect(ImageHelper.isNetworkUrl('https://example.com/a.jpg'), isTrue);
    expect(ImageHelper.isNetworkUrl('not-a-url'), isFalse);
    expect(ImageHelper.isDataUri('data:image/jpeg;base64,AA=='), isTrue);
    expect(ImageHelper.decodeDataUri('data:image/jpeg;base64,AA=='), isNotNull);
  });

  test('OfferModel and ListingModel serialize with rules-aligned fields', () {
    final now = DateTime.now();
    final listing = ListingModel(
      id: 'l_test',
      sellerId: 's1',
      sellerName: 'Aina',
      title: 'Calculator fx-570EX',
      description: 'Clean condition with cover',
      category: 'Electronics',
      type: ListingType.goods,
      price: 55,
      status: 'Available',
      createdAt: now,
    );
    final listingMap = listing.toMap();
    expect(listingMap['listingId'], 'l_test');
    expect(listingMap['sellerId'], 's1');
    expect(listingMap['listingType'], 'Goods');
    expect(listingMap['type'], 'goods');
    expect(listingMap['isAvailable'], isTrue);
    expect(listingMap['isFeatured'], isFalse);

    final offer = OfferModel(
      id: 'o_test',
      listingId: 'l_test',
      listingTitle: 'Calculator fx-570EX',
      listingPrice: 55,
      buyerId: 'b1',
      buyerName: 'Zikry',
      sellerId: 's1',
      sellerName: 'Aina',
      offeredPrice: 45,
      note: 'Meet at PSNZ tomorrow',
      status: 'Pending',
      createdAt: now,
    );
    final offerMap = offer.toMap();
    expect(offerMap['offerId'], 'o_test');
    expect(offerMap['buyerId'], 'b1');
    expect(offerMap['sellerId'], 's1');
    expect(offerMap['status'], 'Pending');
    expect(offerMap['offeredPrice'], 45);
    expect(offerMap['note'], 'Meet at PSNZ tomorrow');
    expect(offerMap['handoverCode'], '');
    expect(offerMap['buyerRated'], isFalse);
    expect(offerMap['sellerRated'], isFalse);
  });

  test('ScamShield validates campus emails, matric IDs, PINs, and scam chats',
      () {
    expect(ScamShield.isCampusEmail('s76229@ocean.umt.edu.my'), isTrue);
    expect(ScamShield.isCampusEmail('student@gmail.com'), isFalse);
    expect(ScamShield.isValidMatricId('S76229'), isTrue);
    expect(ScamShield.isValidMatricId('123'), isFalse);

    final pin = ScamShield.generateHandoverCode();
    expect(RegExp(r'^\d{4}$').hasMatch(pin), isTrue);

    expect(
      ScamShield.analyzeMessage('Can we meet at PSNZ library at 3pm?')
          .isFlagged,
      isFalse,
    );
    expect(
      ScamShield.analyzeMessage('Please bayar dulu RM20 deposit').level,
      ScamRiskLevel.high,
    );
    expect(
      ScamShield.analyzeMessage('Click https://fake-bank.example.com').level,
      ScamRiskLevel.high,
    );
    expect(
      ScamShield.analyzeMessage('Message me on wa.me/60123456789').level,
      ScamRiskLevel.caution,
    );

    final trustedUser = UserModel(
      uid: 'u_trust',
      fullName: 'Aina',
      email: 's70001@ocean.umt.edu.my',
      matricId: 'S70001',
      phone: '0123456789',
      isEmailVerified: true,
      ratingSum: 14,
      ratingCount: 3,
    );
    expect(trustedUser.averageRating, closeTo(4.666, 0.01));
    expect(trustedUser.trustBadgeLabel, 'Trusted Student');

    final flaggedListing = ListingModel(
      id: 'l_flagged',
      sellerId: 'u2',
      sellerName: 'Test',
      title: 'Suspicious Item',
      description: 'Test',
      category: 'Electronics',
      type: ListingType.goods,
      price: 10,
      reportCount: 3,
      createdAt: DateTime.now(),
    );
    expect(flaggedListing.isAutoHidden, isTrue);

    final tx = BoostTransactionModel(
      id: 'tx_1',
      listingId: 'l_flagged',
      listingTitle: 'Test Item',
      sellerId: 'u2',
      sellerName: 'Aina',
      amountRm: 5.0,
      durationDays: 7,
      paymentMethod: 'DuitNow QR',
      referenceCode: 'KT-BOOST-1234',
      receiptRef: 'DN20261231001',
      receiptImageData: 'data:image/jpeg;base64,AA==',
      expiresAt: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now(),
    );
    final txMap = tx.toMap();
    expect(txMap['transactionId'], 'tx_1');
    expect(txMap['amountRm'], 5.0);
    expect(txMap['paymentMethod'], 'DuitNow QR');
    expect(txMap['status'], 'Verified');
  });
}
