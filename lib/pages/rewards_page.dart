import 'package:flutter/material.dart';
import '../database/database_service.dart';
import 'page_shell.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final points = DatabaseService.instance.userRewardPoints;
          final nextMilestone = ((points ~/ 1000) + 1) * 1000;

          return FeaturePage(
            title: 'Rewards',
            description:
                'Earn points for every successful recycling pickup.',
            icon: Icons.stars,
            items: [
              'Current balance: $points points',
              'Next reward at $nextMilestone points',
              'Redeem points for useful offers',
            ],
            actionLabel: 'REDEEM REWARDS',
          );
        },
      );
}
