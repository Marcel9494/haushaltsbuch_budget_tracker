import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/enums/amount_type.dart';
import '../../data/enums/booking_type.dart';
import '../../data/enums/repetition_type.dart';
import '../../data/models/account.dart';
import '../../data/models/booking.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/booking_repository.dart';
import 'account_event.dart';
import 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AccountRepository _accountRepository;
  final BookingRepository? _bookingRepository;

  /// [bookingRepository] wird nur für Saldoanpassungen mit Buchung gebraucht (siehe [UpdateAccount]).
  AccountBloc(this._accountRepository, {BookingRepository? bookingRepository})
      : _bookingRepository = bookingRepository,
        super(AccountInitial()) {
    on<CreateAccount>(_onCreateAccount);
    on<CreateAccounts>(_onCreateAccounts);
    on<LoadAccounts>(_onLoadAccounts);
    on<UpdateAccount>(_onUpdateAccount);
    on<DeleteAccount>(_onDeleteAccount);
  }

  Future<void> _onCreateAccount(CreateAccount event, Emitter<AccountState> emit) async {
    emit(AccountLoading());
    try {
      final Account createdAccount = await _accountRepository.createAccount(event.account);
      emit(AccountCreated(createdAccount));
    } catch (e) {
      if (e.toString().contains('duplicated_account')) {
        emit(AccountError('duplicated_account_error'));
      } else {
        emit(AccountError('create_account_error'));
      }
    }
  }

  Future<void> _onCreateAccounts(CreateAccounts event, Emitter<AccountState> emit) async {
    emit(AccountLoading());
    try {
      await _accountRepository.createAccounts(event.accounts);
      emit(AccountsCreated());
    } catch (e) {
      if (e.toString().contains('duplicated_account')) {
        emit(AccountError('duplicated_account_error'));
      } else {
        emit(AccountError('create_accounts_error'));
      }
    }
  }

  Future<void> _onLoadAccounts(LoadAccounts event, Emitter<AccountState> emit) async {
    emit(AccountLoading());
    try {
      final List<Account> accounts = await _accountRepository.loadAccounts(filteredAccountIds: event.filterAccountIds);
      emit(AccountListLoaded(accounts));
    } catch (e) {
      emit(AccountError('load_accounts_error'));
    }
  }

  Future<void> _onUpdateAccount(UpdateAccount event, Emitter<AccountState> emit) async {
    try {
      final Account updatedAccount = await _accountRepository.updateAccount(event.account);
      final Booking? balanceAdjustmentBooking = _buildBalanceAdjustmentBooking(event);
      if (balanceAdjustmentBooking != null) {
        try {
          // Der Kontostand ist oben schon gesetzt, die Buchung verändert ihn deshalb nicht mehr.
          await _bookingRepository!.createBooking(balanceAdjustmentBooking);
        } catch (e) {
          emit(AccountError('create_booking_error'));
          return;
        }
      }
      emit(AccountUpdated(updatedAccount));
    } catch (e) {
      if (e.toString().contains('duplicated_account')) {
        emit(AccountError('duplicated_account_error'));
      } else {
        emit(AccountError('update_account_error'));
      }
    }
  }

  /// Buchung über die Differenz zwischen altem und neuem Kontostand, dem Konto zugeordnet.
  /// Liefert `null`, wenn keine Buchung gewünscht ist oder sich der Kontostand nicht geändert hat.
  Booking? _buildBalanceAdjustmentBooking(UpdateAccount event) {
    final double? previousBalance = event.previousBalance;
    final String? title = event.balanceAdjustmentTitle;
    if (previousBalance == null || title == null || _bookingRepository == null) {
      return null;
    }
    final double difference = event.account.balance - previousBalance;
    if (difference == 0) {
      return null;
    }
    final DateTime now = DateTime.now();
    return Booking(
      bookingType: difference > 0 ? BookingType.income : BookingType.expense,
      title: title,
      amount: difference.abs(),
      amountType: difference > 0 ? AmountType.active : AmountType.variable,
      bookingDate: DateTime(now.year, now.month, now.day),
      repetitionType: RepetitionType.noRepetition,
      categoryId: null,
      debitAccountId: event.account.id,
      targetAccountId: null,
      goalId: null,
      isBooked: true,
    );
  }

  Future<void> _onDeleteAccount(DeleteAccount event, Emitter<AccountState> emit) async {
    try {
      await _accountRepository.deleteAccount(event.accountId, event.transferAccount);
      final List<Account> accounts = await _accountRepository.loadAccounts();
      emit(AccountListLoaded(accounts));
    } catch (e) {
      emit(AccountError('delete_account_error'));
    }
  }
}
