import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../blocs/onboarding_account/onboarding_account_bloc.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/app_flushbar.dart';
import '../../../../core/utils/dialogs/show_add_account_dialog.dart';
import '../../../../data/enums/account_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_account.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/buttons/onboarding_add_button.dart';
import '../widgets/cards/onboarding_info_card.dart';
import '../widgets/cards/selectable_onboarding_card.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/navigation/onboarding_navigation.dart';

class AccountOnboardingPage extends StatefulWidget {
  const AccountOnboardingPage({super.key});

  @override
  State<AccountOnboardingPage> createState() => _AccountOnboardingPageState();
}

class _AccountOnboardingPageState extends State<AccountOnboardingPage> {
  final TextEditingController _accountNameController = TextEditingController();
  final ScrollController _accountScrollController = ScrollController();

  /// Zuletzt geladene Konten. Damit bleibt die Seite beim Hinzufügen und bei Fehlern sichtbar.
  List<OnboardingAccount>? _onboardingAccounts;

  @override
  void initState() {
    super.initState();
    context.read<OnboardingAccountBloc>().add(LoadOnboardingAccounts(context: context));
  }

  void _scrollToListEnd() {
    final controller = _accountScrollController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!controller.hasClients) {
        return;
      }
      controller.animateTo(
        controller.position.maxScrollExtent,
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocConsumer<OnboardingAccountBloc, OnboardingAccountState>(
      listener: (context, state) {
        // Fehler beim Hinzufügen oder Auswählen als Hinweis anzeigen, die Auswahl bleibt bearbeitbar.
        if (state is OnboardingAccountError && _onboardingAccounts != null) {
          AppFlushbar.show(context, message: t.translate(state.message));
        }
      },
      builder: (context, state) {
        if (state is OnboardingAccountsLoaded) {
          _onboardingAccounts = state.onboardingAccounts;
        }
        final onboardingAccounts = _onboardingAccounts;
        if (onboardingAccounts == null) {
          if (state is OnboardingAccountError) {
            return Scaffold(body: ErrorText(errorMessage: state.message));
          }
          return const Scaffold(body: CircularLoadingIndicator());
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(t.translate('select_accounts')),
            bottom: const OnboardingProgressBar(
              progressBar1State: OnboardingProgressbarType.completed,
              progressBar2State: OnboardingProgressbarType.active,
            ),
          ),
          body: AnimationLimiter(
            child: ListView(
              controller: _accountScrollController,
              padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 12.0),
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: listAnimationDurationInMs),
                childAnimationBuilder: (child) => SlideAnimation(
                  verticalOffset: 40.0,
                  child: FadeInAnimation(child: child),
                ),
                children: [
                  OnboardingInfoCard(
                    description: t.translate('select_accounts_description'),
                    hint: t.translate('change_accounts_later'),
                  ),
                  const SizedBox(height: 8.0),
                  for (final onboardingAccount in onboardingAccounts)
                    SelectableOnboardingCard(
                      title: onboardingAccount.accountName,
                      isSelected: onboardingAccount.isSelected,
                      onPressed: () => context.read<OnboardingAccountBloc>().add(SelectOnboardingAccount(
                            onboardingAccounts: onboardingAccounts,
                            updatingOnboardingAccount: onboardingAccount,
                          )),
                    ),
                  const SizedBox(height: 12.0),
                  Center(
                    child: OnboardingAddButton(
                      text: t.translate('create_additional_account'),
                      onPressed: () => showAddAccountDialog(
                        context,
                        _accountNameController,
                        (name) async {
                          context.read<OnboardingAccountBloc>().add(AddOnboardingAccount(
                                onboardingAccounts: onboardingAccounts,
                                onboardingAccount:
                                    OnboardingAccount(accountName: name, accountType: AccountType.account, isSelected: true, balance: 0.0),
                              ));
                          _scrollToListEnd();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const OnboardingNavigation(
            nextRoute: completedOnboardingRoute,
            nextButtonText: 'complete',
          ),
        );
      },
    );
  }
}
