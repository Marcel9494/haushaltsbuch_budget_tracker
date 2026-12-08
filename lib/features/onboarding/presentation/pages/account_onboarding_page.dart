import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../blocs/onboarding_account/onboarding_account_bloc.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/dialogs/show_add_account_dialog.dart';
import '../../../../data/enums/account_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_account.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/buttons/onboarding_add_button.dart';
import '../widgets/cards/selectable_onboarding_card.dart';
import '../widgets/deco/onboarding_header.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/layout/onboarding_scaffold.dart';
import '../widgets/navigation/onboarding_navigation.dart';

class AccountOnboardingPage extends StatefulWidget {
  const AccountOnboardingPage({super.key});

  @override
  State<AccountOnboardingPage> createState() => _AccountOnboardingPageState();
}

class _AccountOnboardingPageState extends State<AccountOnboardingPage> {
  static const double _horizontalPadding = OnboardingScaffold.horizontalPadding;

  final TextEditingController _accountNameController = TextEditingController();
  final ScrollController _accountScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<OnboardingAccountBloc>().add(LoadOnboardingAccounts(context: context));
  }

  void _scrollToListEnd() {
    final controller = _accountScrollController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    return BlocBuilder<OnboardingAccountBloc, OnboardingAccountState>(
      builder: (context, state) {
        if (state is OnboardingAccountLoading) {
          return const OnboardingScaffold(child: CircularLoadingIndicator());
        } else if (state is OnboardingAccountsLoaded) {
          return OnboardingScaffold(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(_horizontalPadding, 16.0, _horizontalPadding, 0.0),
                  child: OnboardingProgressBar(
                    progressBar1State: OnboardingProgressbarType.completed,
                    progressBar2State: OnboardingProgressbarType.active,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_horizontalPadding, 24.0, _horizontalPadding, 12.0),
                  child: OnboardingHeader(
                    title: t.translate('select_accounts'),
                    description: t.translate('select_accounts_description'),
                    hint: t.translate('change_accounts_later'),
                  ),
                ),
                Expanded(
                  child: AnimationLimiter(
                    child: ListView.builder(
                      controller: _accountScrollController,
                      itemCount: state.onboardingAccounts.length,
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding, vertical: 4.0),
                      itemBuilder: (context, index) {
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: listAnimationDurationInMs),
                          child: SlideAnimation(
                            verticalOffset: 40.0,
                            child: FadeInAnimation(
                              child: SelectableOnboardingCard(
                                title: state.onboardingAccounts[index].accountName,
                                isSelected: state.onboardingAccounts[index].isSelected,
                                onPressed: () => context.read<OnboardingAccountBloc>().add(SelectOnboardingAccount(
                                      onboardingAccounts: state.onboardingAccounts,
                                      updatingOnboardingAccount: state.onboardingAccounts[index],
                                    )),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_horizontalPadding, 8.0, _horizontalPadding, 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OnboardingAddButton(
                        text: t.translate('create_additional_account'),
                        onPressed: () => showAddAccountDialog(
                          context,
                          _accountNameController,
                          (name) async {
                            context.read<OnboardingAccountBloc>().add(AddOnboardingAccount(
                                  onboardingAccounts: state.onboardingAccounts,
                                  onboardingAccount:
                                      OnboardingAccount(accountName: name, accountType: AccountType.account, isSelected: true, balance: 0.0),
                                ));
                            _scrollToListEnd();
                          },
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      const OnboardingNavigation(
                        nextRoute: completedOnboardingRoute,
                        nextButtonText: 'complete',
                        showBackRoute: true,
                        backRoute: dashboardOnboardingRoute,
                        backButtonText: 'back',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else if (state is OnboardingAccountError) {
          return OnboardingScaffold(child: ErrorText(errorMessage: state.message));
        }
        return const SizedBox.shrink();
      },
    );
  }
}
