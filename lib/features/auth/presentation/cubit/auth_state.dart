import 'package:equatable/equatable.dart';

import '../../domain/entities/tmdb_account.dart';

enum AuthStatus {
  initial,
  unauthenticated,
  authorizing,
  authenticated,
  guest,
  sessionValidationError,
}

enum AuthFlowAction { signIn, signUp }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.activeAction,
    this.failedAction,
    this.isAwaitingApproval = false,
    this.showSignUpReturnPrompt = false,
    this.account,
    this.isAccountLoading = false,
    this.accountErrorMessage,
    this.errorMessage,
    this.errorNonce = 0,
  });

  final AuthStatus status;
  final AuthFlowAction? activeAction;
  final AuthFlowAction? failedAction;
  final bool isAwaitingApproval;
  final bool showSignUpReturnPrompt;
  final TmdbAccount? account;
  final bool isAccountLoading;
  final String? accountErrorMessage;
  final String? errorMessage;
  final int errorNonce;

  bool get isAuthorizing => status == AuthStatus.authorizing;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isGuest => status == AuthStatus.guest;

  AuthState copyWith({
    AuthStatus? status,
    AuthFlowAction? activeAction,
    bool clearActiveAction = false,
    AuthFlowAction? failedAction,
    bool clearFailedAction = false,
    bool? isAwaitingApproval,
    bool? showSignUpReturnPrompt,
    TmdbAccount? account,
    bool clearAccount = false,
    bool? isAccountLoading,
    String? accountErrorMessage,
    bool clearAccountError = false,
    String? errorMessage,
    bool clearError = false,
    int? errorNonce,
  }) {
    return AuthState(
      status: status ?? this.status,
      activeAction: clearActiveAction
          ? null
          : (activeAction ?? this.activeAction),
      failedAction: clearFailedAction
          ? null
          : (failedAction ?? this.failedAction),
      isAwaitingApproval: isAwaitingApproval ?? this.isAwaitingApproval,
      showSignUpReturnPrompt:
          showSignUpReturnPrompt ?? this.showSignUpReturnPrompt,
      account: clearAccount ? null : (account ?? this.account),
      isAccountLoading: isAccountLoading ?? this.isAccountLoading,
      accountErrorMessage: clearAccountError
          ? null
          : (accountErrorMessage ?? this.accountErrorMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorNonce: errorNonce ?? this.errorNonce,
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeAction,
    failedAction,
    isAwaitingApproval,
    showSignUpReturnPrompt,
    account,
    isAccountLoading,
    accountErrorMessage,
    errorMessage,
    errorNonce,
  ];
}
