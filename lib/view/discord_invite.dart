import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mergewarden/model/secrets.dart';
import 'package:mergewarden/utils/colors.dart';
import 'package:mergewarden/utils/extension.dart';
import 'package:mergewarden/utils/strings.dart';
import 'package:web/web.dart' as web;

void openDiscordLink() async => web.window.open(discordUrl);
void openGoogleFormLink() async => web.window.open(formUrl);

/// A Text Button that launches the stylized Merge Warden Discord Invitation Portal.
class DiscordInviteButton extends StatelessWidget {

  const DiscordInviteButton({super.key});

  void showDiscordPopup(BuildContext context) {
    showAdaptiveDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          constraints: BoxConstraints(maxWidth: min(450,context.screenSize.width*0.5)),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Theme Header
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: cCard,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children: [
                        SizedBox(width: kMinInteractiveDimension,),
                        Image.asset('outpost.png', height: 50,width: 50,),
                        CloseButton(color: Colors.white,),
                      ],),

                      const SizedBox(height: 8),
                      const Text(
                        "MERGE WARDEN OUTPOST",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "The Official Community Conservatory",
                        style: TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),

                // Portal Description Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24,vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        "Step through the portal into our community conservatory! The Outpost is where players and the developer gather to cultivate the ultimate experience for the gardener community.",
                        style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
                      ),
                      const SizedBox(height: 20),

                      // Landmark Features
                      _buildFeatureRow(Icons.rule,Colors.brown, "The Warden's Code", "Decent, organized spaces managed by Guards."),//"📜",
                      _buildFeatureRow(Icons.info_outlined,Colors.blue, "Crowdsourced Ledgers", "Contribute to every bit of information from prices to loots, directly to our database."),//"🗃️",
                      _buildFeatureRow(Icons.science_outlined, Colors.green, "Mutation Watcher Feeds", "Get real-time patch updates, new releases, and suggest changes direct from/to the engineering soil."),//"🔬",
                      _buildFeatureRow(Icons.notifications_on_outlined,Colors.amber,"Notifications", "Get real-time updates on game alerts not provided by MG, managed by Warden caretaker."),//"🔔",

                      const SizedBox(height: 15),
                      Text('Since discord invites expire, you will have to email developer to receive a valid link.',style: hintStyle,),
                      const SizedBox(height: 15),
                      Text(
                        "Alternatively, you can contribute by filling a google form that is anonymous, and collects extensive information ONLY.",
                        style: TextStyle(color: Colors.black87, fontSize: 14, height: 1.4),
                      ),
                      // Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text("Fill Google Form", style: TextStyle(color: Colors.black54)),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: openDiscordLink,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:cDiscord,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: const Text("Email For Discord Invite"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildFeatureRow(IconData icon,Color color, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,size: 20,color: color,),
          // Text(emoji, style: TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1B4D3E))),
                const SizedBox(height: 2),
                Text(description, style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.2)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => showDiscordPopup(context),
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF1B4D3E),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      icon: const Icon(Icons.forum_outlined, size: 18),
      label: const Text(
        "Join our Discord Outpost",
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, decoration: TextDecoration.underline),
      ),
    );
  }
}

/// Displays the redesigned "Cultivate the Ledger / Merge Warden Outpost" modal.
/// Highlights the two primary contribution pathways (Google Form & Discord)
/// followed by the secondary Discord community perks.
Future<void> showContributeOutpostDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (context) => ContributeOutpostModal(),
  );
}

class ContributeOutpostModal extends StatelessWidget {
  const ContributeOutpostModal({super.key,});

  // Palette matched to Merge Warden's botanical sage & parchment theme
  static const Color _bodyBg = Color(0xFFF2EFE9);
  static const Color _cardBg = Color(0xFFE7E3D8);
  static const Color _borderCol = Color(0xFFD0CBBF);
  static const Color _primaryText = Color(0xFF2B3528);
  static const Color _secondaryText = Color(0xFF5A6556);
  static const Color _accentGreen = Color(0xFF3E6B3E);
  static const Color _accentGold = Color(0xFFB8860B);
  static const Color cDiscord = Color(0xFF5865F2);
  static const Color cGoogleForms = Color(0xFF7248B9);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            color: _bodyBg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(context),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Every item stat, price, and loot drop in Merge Warden is cultivated by players like you. Choose how you’d like to contribute missing data to the conservatory:',
                          style: TextStyle(
                            color: _primaryText,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // --- PRIMARY SECTION: WAYS TO CONTRIBUTE ---
                        const _SectionLabel(title: 'WAYS TO CONTRIBUTE DATA'),
                        const SizedBox(height: 10),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final googleFormCard = _ContributionCard(
                              assetName: 'forms.webp',
                              iconColor: _accentGreen,
                              badgeText: 'DIRECT LINK',
                              badgeBg: cGoogleForms,
                              title: 'Quick Contribution Form',
                              description:
                              'Submit missing item stats, prices, or chain stages directly—no account or invite needed.',
                              actionLabel: 'Open Google Form',
                              actionIcon: Icons.open_in_new_rounded,
                              isPrimary: true,
                              onPressed: openGoogleFormLink,
                            );

                            final discordCard = _ContributionCard(
                              assetName: 'discord.webp',
                              iconColor: cDiscord,
                              badgeText: 'INVITE REQUIRED',
                              badgeBg: cDiscord,
                              title: 'Merge Warden Outpost (Discord)',
                              description:
                              'Share discovery screenshots, verify edge-case stats, and collaborate directly with the developer.',
                              footnote:
                              'Since Discord invites expire, email the developer to receive an active invite link.',
                              actionLabel: 'Email for Invite',
                              actionIcon: Icons.mail_outline_rounded,
                              isPrimary: false,
                              onPressed: () => web.window.open('mailto:$sDeveloperEmail?subject=Merge%20Warden%20Discord%20Invite'),
                              onCopyEmail: () {
                                Clipboard.setData(ClipboardData(text: sDeveloperEmail));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Copied developer email to clipboard!'),
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            );

                            if (constraints.maxWidth < 520) {
                              return Column(
                                children: [
                                  googleFormCard,
                                  const SizedBox(height: 12),
                                  discordCard,
                                ],
                              );
                            }

                            return IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: googleFormCard),
                                  const SizedBox(width: 12),
                                  Expanded(child: discordCard),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                        const Divider(color: _borderCol, height: 1),
                        const SizedBox(height: 16),

                        // --- SECONDARY SECTION: DISCORD ADD-ON FEATURES ---
                        const _SectionLabel(
                          title: 'ALSO INSIDE THE DISCORD OUTPOST',
                        ),
                        const SizedBox(height: 12),

                        const _AddonFeatureRow(
                          icon: Icons.science_outlined,
                          iconColor: Color(0xFF2E8B57),
                          title: 'Mutation Watcher Feeds',
                          subtitle:
                          'Get real-time patch updates, new releases, and suggest changes direct to the engineering soil.',
                        ),
                        const SizedBox(height: 12),
                        const _AddonFeatureRow(
                          icon: Icons.notifications_active_outlined,
                          iconColor: _accentGold,
                          title: 'Notifications',
                          subtitle:
                          'Get real-time updates on game alerts not provided by MG, managed by Warden caretaker.',
                        ),
                        const SizedBox(height: 12),
                        const _AddonFeatureRow(
                          icon: Icons.rule_folder_outlined,
                          iconColor: Color(0xFF9E4747),
                          title: "The Warden's Code",
                          subtitle:
                          'Decent, organized spaces managed by Guards.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      color: cCard,
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              Icon(
                Icons.eco_outlined,
                color: cCreme,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'CULTIVATE THE LEDGER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              Spacer(),
              // TextButton(
              //     onPressed: ()=>showAdaptiveDialog(context: context,builder: (context) => ProgressiveMissingInspector(title: 'Knowledge Base', node: mergeChains.map((e) => e.toJson(),).toList().asMap()),),
              //     child: Text('Check Missing Data',style: TextStyle(color: cCreme),)
              // ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white, size: 22),
                tooltip: 'Close',
                splashRadius: 20,
              )
            ],
          ),

        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF5A6556),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _ContributionCard extends StatelessWidget {
  final String assetName;
  final Color iconColor;
  final String badgeText;
  final Color badgeBg;
  final String title;
  final String description;
  final String? footnote;
  final String actionLabel;
  final IconData actionIcon;
  final bool isPrimary;
  final VoidCallback onPressed;
  final VoidCallback? onCopyEmail;

  const _ContributionCard({
    required this.assetName,
    required this.iconColor,
    required this.badgeText,
    required this.badgeBg,
    required this.title,
    required this.description,
    this.footnote,
    required this.actionLabel,
    required this.actionIcon,
    required this.isPrimary,
    required this.onPressed,
    this.onCopyEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // width: 500,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ContributeOutpostModal._cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset('assets/$assetName', height: 20,width: 20,),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: ContributeOutpostModal._primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              color: ContributeOutpostModal._secondaryText,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: Icon(actionIcon, size: 16),
                  label: Text(actionLabel),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ContributeOutpostModal._primaryText,
                    side:  BorderSide(
                      color: badgeBg.withAlpha(150),
                      width: 2
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (onCopyEmail != null) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Copy developer email',
                  child: InkWell(
                    onTap: onCopyEmail,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: ContributeOutpostModal._borderCol,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: ContributeOutpostModal._primaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AddonFeatureRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _AddonFeatureRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: ContributeOutpostModal._secondaryText,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}