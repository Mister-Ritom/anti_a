import 'package:flutter/material.dart';

import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class IconHelper {
  static Widget getIcon(String input) {
    final lower = input.toLowerCase().trim();

    // 1. Brand Specifics (Highest Priority) - Using AnyLogo where possible if imported, else FontAwesome
    // Try to use FlutterAnyLogo pattern if available, or just robust FontAwesome
    
    // Subscriptions/Media
    if (lower.contains('netflix')) return const FaIcon(FontAwesomeIcons.n, color: Color(0xFFE50914)); // Netflix Red
    if (lower.contains('youtube')) return const FaIcon(FontAwesomeIcons.youtube, color: Color(0xFFFF0000)); // YouTube Red
    if (lower.contains('amazon')) return const FaIcon(FontAwesomeIcons.amazon, color: Color(0xFFFF9900));
    if (lower.contains('apple')) return const FaIcon(FontAwesomeIcons.apple, color: Colors.white);
    if (lower.contains('spotify')) return const FaIcon(FontAwesomeIcons.spotify, color: Color(0xFF1DB954)); // Spotify Green
    
    // Tech
    if (lower.contains('google')) return const FaIcon(FontAwesomeIcons.google, color: Colors.blue);
    if (lower.contains('github')) return const FaIcon(FontAwesomeIcons.github, color: Colors.white);

    // 2. Category Specifics
    // Food & Drink (User requested: Pizza, Rice)
    if (lower.contains('pizza') || lower.contains('dominos')) return const FaIcon(FontAwesomeIcons.pizzaSlice, color: Colors.orange);
    if (lower.contains('burger') || lower.contains('mcdonald')) return const FaIcon(FontAwesomeIcons.burger, color: Colors.orangeAccent);
    if (lower.contains('coffee') || lower.contains('starbucks') || lower.contains('cafe')) return const FaIcon(FontAwesomeIcons.mugHot, color: Colors.brown);
    if (lower.contains('rice') || lower.contains('meal') || lower.contains('bowl')) return const FaIcon(FontAwesomeIcons.bowlRice, color: Colors.white70);
    if (lower.contains('beer') || lower.contains('pub') || lower.contains('bar')) return const FaIcon(FontAwesomeIcons.beerMugEmpty, color: Colors.amber);
    
    // Transport
    if (lower.contains('uber')) return const FaIcon(FontAwesomeIcons.uber, color: Colors.white);
    if (lower.contains('flight') || lower.contains('air') || lower.contains('ticket')) return const FaIcon(FontAwesomeIcons.plane, color: Colors.blueAccent);
    if (lower.contains('fuel') || lower.contains('gas') || lower.contains('petrol')) return const FaIcon(FontAwesomeIcons.gasPump, color: Colors.redAccent);
    if (lower.contains('taxi') || lower.contains('cab')) return const FaIcon(FontAwesomeIcons.taxi, color: Colors.yellow);
    if (lower.contains('train') || lower.contains('metro')) return const FaIcon(FontAwesomeIcons.train, color: Colors.blueGrey);

    // Health
    if (lower.contains('medicine') || lower.contains('pill') || lower.contains('doctor')) return const FaIcon(FontAwesomeIcons.briefcaseMedical, color: Colors.red);
    if (lower.contains('dental') || lower.contains('dentist')) return const FaIcon(FontAwesomeIcons.tooth, color: Colors.white);
    if (lower.contains('therapy')) return const FaIcon(FontAwesomeIcons.brain, color: Colors.pinkAccent);

    // Education
    if (lower.contains('book') || lower.contains('stationery')) return const FaIcon(FontAwesomeIcons.book, color: Colors.brown);
    if (lower.contains('course') || lower.contains('tuition') || lower.contains('class')) return const FaIcon(FontAwesomeIcons.graduationCap, color: Colors.blue);
    
    // Bills / Utilities
    if (lower.contains('electricity') || lower.contains('power')) return const FaIcon(FontAwesomeIcons.bolt, color: Colors.yellowAccent);
    if (lower.contains('water')) return const FaIcon(FontAwesomeIcons.faucetDrip, color: Colors.blue);
    if (lower.contains('internet') || lower.contains('wifi')) return const FaIcon(FontAwesomeIcons.wifi, color: Colors.cyan);
    if (lower.contains('rent')) return const FaIcon(FontAwesomeIcons.house, color: Colors.indigo);
    
    // Gifts / Charity
    if (lower.contains('gift') || lower.contains('birthday') || lower.contains('wedding')) return const FaIcon(FontAwesomeIcons.gift, color: Colors.pink);
    if (lower.contains('charity') || lower.contains('donation')) return const FaIcon(FontAwesomeIcons.handHoldingHeart, color: Colors.redAccent);

    // Shopping (User requested: Clothes, Groceries)
    if (lower.contains('grocery') || lower.contains('market') || lower.contains('mart') || lower.contains('supermarket')) return const FaIcon(FontAwesomeIcons.basketShopping, color: Colors.green);
    if (lower.contains('clothes') || lower.contains('fashion') || lower.contains('shirt') || lower.contains('dress')) return const FaIcon(FontAwesomeIcons.shirt, color: Colors.indigo);
    if (lower.contains('shoes') || lower.contains('sneakers')) return const FaIcon(FontAwesomeIcons.shoePrints, color: Colors.orange);
    if (lower.contains('bag') || lower.contains('purse')) return const FaIcon(FontAwesomeIcons.bagShopping, color: Colors.pink);
    if (lower.contains('furniture') || lower.contains('sofa')) return const FaIcon(FontAwesomeIcons.couch, color: Colors.brown);
    if (lower.contains('electronic') || lower.contains('camera')) return const FaIcon(FontAwesomeIcons.camera, color: Colors.grey);

    // 3. Broad Category Fallbacks
    if (lower.contains('subscription') || lower.contains('prime')) return const Icon(Icons.subscriptions, color: Colors.red);
    if (lower.contains('food') || lower.contains('dinner') || lower.contains('lunch')) return const Icon(Icons.restaurant, color: Colors.orange);
    if (lower.contains('travel') || lower.contains('trip')) return const Icon(Icons.luggage, color: Colors.teal);
    if (lower.contains('game') || lower.contains('steam') || lower.contains('ps5')) return const Icon(Icons.gamepad, color: Colors.purple);
    if (lower.contains('gym') || lower.contains('fitness')) return const Icon(Icons.fitness_center, color: Colors.grey);
    
    // 4. Tech / Apps
    if (lower.contains('app') || lower.contains('software')) return const Icon(Icons.apps, color: Colors.blue);

    // 5. Generic Fallback
    return const Icon(Icons.receipt_long, color: Colors.white54);
  }
}
