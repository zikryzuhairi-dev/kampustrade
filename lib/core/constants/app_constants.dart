import 'package:flutter/material.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String detail = '/detail';
  static const String form = '/form';
  static const String chat = '/chat';
  static const String activeChats = '/chats';
  static const String savedItems = '/saved';
  static const String settings = '/settings';
  static const String about = '/about';
}

class AppConstants {
  static const String appName = 'KampusTrade';
  static const String appVersion = '4.2';
  static const String communityTagline = 'Built by Students, for Campus';
  static const double featuredAdPriceRm = 5.0;
  static const int featuredAdDays = 7;
  static const String duitNowMerchantName =
      'MUHAMMAD ZIKRY ZUHAIRI BIN SHAHRIZAL';
  static const String duitNowQrAssetPath = 'assets/images/duitnow_qr.jpg';

  static const List<String> goodsCategories = [
    'Electronics',
    'Books',
    'Room Essentials',
    'Personal Items',
  ];

  static const List<String> serviceCategories = [
    'Tutoring',
    'Tech Repair',
    'Runner Services',
    'Design & Printing',
  ];

  static const List<String> allFilterCategories = [
    'All',
    'Electronics',
    'Books',
    'Room Essentials',
    'Personal Items',
    'Tutoring',
    'Tech Repair',
    'Runner Services',
    'Design & Printing',
  ];

  static const List<String> conditions = [
    'Brand New',
    'Like New',
    'Good',
    'Well Used',
    'Service Session',
  ];

  static const List<String> meetupZones = [
    'Library Safe-Zone (PSNZ)',
    'Kompleks Siswa (KKS)',
    'FSKM Foyer',
    'Campus Cafe (Kafe Siswa)',
    'Kolej Kediaman Lobby',
  ];

  static IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
      case 'electronics / gadgets':
        return Icons.devices_other_outlined;
      case 'books':
      case 'academic / books':
        return Icons.menu_book_outlined;
      case 'room essentials':
      case 'room':
        return Icons.chair_outlined;
      case 'personal items':
        return Icons.backpack_outlined;
      case 'tutoring':
        return Icons.school_outlined;
      case 'tech repair':
        return Icons.build_outlined;
      case 'runner services':
        return Icons.directions_run_outlined;
      case 'design & printing':
      case 'printing & assignment help':
        return Icons.print_outlined;
      default:
        return Icons.storefront_outlined;
    }
  }
}
