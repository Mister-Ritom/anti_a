import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:confetti/confetti.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
 

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/preferences_service.dart';

import '../widgets/transaction_tile.dart';
import '../widgets/add_balance_modal.dart';
import '../screens/settings_screen.dart';
import '../screens/savings_goal_screen.dart';
import '../theme/app_theme.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    // Listen for impulse saves to trigger confetti (could use event bus or provider, 
    // but for MVP we will rely on returning to this screen or checking streams if feasible)
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    final prefs = Provider.of<PreferencesService>(context); // Listen to prefs 
    final cur = prefs.currency;
    
    // Get theme extension safely
    final themeColors = Theme.of(context).extension<AppColorsExtension>()!;

    return Scaffold(
      // Background color is now handled by theme: ThemeData.scaffoldBackgroundColor
      body: Stack(
        children: [
          // Content
          StreamBuilder<QuerySnapshot>(
            stream: firestoreService.streamTransactions(),
            builder: (context, snapshot) {
               if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
               
               final transactions = snapshot.data?.docs ?? [];
               // Calculate Totals
               double totalIncome = 0;
               double totalExpense = 0;
               double impulseSaved = 0;

               // Prepare Chart Data
               List<FlSpot> spots = [];
               double runningBalance = 0;
               
               // Reverse for chronological calculation for chart, but lists needs latest first
               final chronological = transactions.reversed.toList();
               
               for (int i = 0; i < chronological.length; i++) {
                 final data = chronological[i].data() as Map<String, dynamic>;
                 final double amount = (data['amount'] as num).toDouble();
                 final bool isIncome = data['isIncome'] ?? false;
                 final bool isImpulse = data['isImpulseSave'] ?? false;
                 
                 if (isIncome) {
                   totalIncome += amount;
                   runningBalance += amount;
                 } else if (isImpulse) {
                   impulseSaved += amount;
                   // Impulse stays in wallet as "saved"
                 } else {
                   totalExpense += amount;
                   runningBalance -= amount;
                 }
                 
                 spots.add(FlSpot(i.toDouble(), runningBalance));
               }

               double availableBalance = totalIncome - totalExpense;

               return CustomScrollView(
                 controller: _scrollController,
                 slivers: [
                   _buildSliverAppBar(authService),
                   SliverToBoxAdapter(
                     child: Padding(
                       padding: const EdgeInsets.all(20),
                       child: Column(
                         children: [
                           // Credit Card
                           _buildGradientCard(availableBalance, impulseSaved, cur, themeColors, authService.currentUser?.displayName),
                           const SizedBox(height: 24),
                           
                           // Insights Graph
                           _buildSpendingGraph(spots, themeColors),
                           const SizedBox(height: 24),
                           
                           // Transaction List Header
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                               Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                               IconButton(
                                 icon: const Icon(Icons.sort, color: Colors.grey),
                                 onPressed: () {}, // Sort logic placeholder
                               )
                             ],
                           ),
                         ],
                       ),
                     ),
                   ),
                   
                   // Transaction List
                   if (transactions.isEmpty)
                      const SliverToBoxAdapter(child: Center(child: Text("No transactions yet", style: TextStyle(color: Colors.grey))))
                   else 
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final data = transactions[index].data() as Map<String, dynamic>;
                            return TransactionTile(
                              data: data,
                              id: transactions[index].id,
                              currency: cur,
                              themeColors: themeColors,
                            );
                          },
                          childCount: transactions.length,
                        ),
                      ),
                      
                   const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                 ],
               );
            },
          ),

          // Confetti Overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive, 
              shouldLoop: false, 
              colors: [themeColors.accentColor, Colors.white, Colors.orangeAccent],
            ),
          ),
          
          // FAB
          Positioned(
            bottom: 30,
            right: 20,
            child: FloatingActionButton(
              onPressed: () => showModalBottomSheet<bool>(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (_) => const AddBalanceModal(),
              ).then((result) {
                if (result == true) {
                  _confettiController.play();
                }
              }),
              backgroundColor: themeColors.accentColor,
              child: const Icon(Icons.add, color: Colors.black, size: 30),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(AuthService authService) {
    // Access theme inside builder if not passed, but we can rely on Theme.of(context) inside if we wanted.
    // However, SliverAppBar background usually needs to match scaffold or be transparent.
    // AppTheme.midnightBlack was hardcoded.
    
    return SliverAppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      expandedHeight: 80,
      floating: true,
      pinned: false,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Theme.of(context).extension<AppColorsExtension>()!.surfaceGradient.colors.first,
          child: const Icon(Icons.person, color: Colors.white),
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.bar_chart, color: Theme.of(context).extension<AppColorsExtension>()!.accentColor),
           onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsGoalScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.grey),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 60, bottom: 16),
        title: Text(
          'Anti-A',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white, 
          ),
        ),
      ),
    );
  }

  Widget _buildGradientCard(double balance, double impulseSaved, String cur, AppColorsExtension themeColors, String? userName) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        gradient: themeColors.mainGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: themeColors.accentColor.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Glass Texture overlay
          Positioned(
             right: -50, top: -50,
             child: Container(
               width: 200, height: 200,
               decoration: BoxDecoration(
                 color: Colors.white.withValues(alpha: 0.1),
                 shape: BoxShape.circle,
               ),
             ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Balance', style: TextStyle(color: Colors.white70)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(userName ?? 'Anti-A', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$cur ${balance.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                     Row(
                      children: [
                        const Icon(Icons.savings, color: Colors.white70, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          'Impulse Savings: $cur ${impulseSaved.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpendingGraph(List<FlSpot> spots, AppColorsExtension themeColors) {
    if (spots.isEmpty) return const SizedBox();
    
    // Normalize data for better visuals if needed, but fl_chart handles auto-scaling.
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeColors.subtleCardColor, // Card-like background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: themeColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           const Text("Spending Insights", style: TextStyle(color: Colors.grey)),
           const SizedBox(height: 16),
           Expanded(
             child: LineChart(
               LineChartData(
                 gridData: const FlGridData(show: false),
                 titlesData: const FlTitlesData(show: false),
                 borderData: FlBorderData(show: false),
                 lineBarsData: [
                   LineChartBarData(
                     spots: spots.length > 20 ? spots.sublist(spots.length - 20) : spots,
                     isCurved: true,
                     gradient: themeColors.mainGradient,
                     barWidth: 4,
                     isStrokeCapRound: true,
                     belowBarData: BarAreaData(
                       show: true,
                       gradient: LinearGradient(
                         colors: [themeColors.accentColor.withValues(alpha: 0.3), Colors.transparent],
                         begin: Alignment.topCenter,
                         end: Alignment.bottomCenter
                       ),
                     ),
                     dotData: const FlDotData(show: false),
                   ),
                 ],
               ),
             ),
           ),
        ],
      ),
    );
  }


}
