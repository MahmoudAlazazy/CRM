/// What the server says when a signup has been parked and its code mailed.
class SignupStart {
  const SignupStart({
    required this.verificationId,
    required this.message,
    required this.sandbox,
  });

  final String verificationId;
  final String message;

  /// True while the mail account has no verified domain: the code reaches the
  /// account owner's own address only. It is a property of the mailer, not of
  /// this address, so saying it reveals nothing about who has an account.
  final bool sandbox;
}
