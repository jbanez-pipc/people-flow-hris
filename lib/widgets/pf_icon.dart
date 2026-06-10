import 'package:flutter/widgets.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

/// Maps the design's custom rounded-stroke icon names (e.g. `house`, `chevronLeft`,
/// `fileText`) to the closest [PhosphorIcons] equivalent.
///
/// The original icons are drawn at `strokeWidth` 1.8–2.6; we approximate that
/// distinction with the regular constants (thin strokes) vs the `Bold`
/// constants (thick strokes, `weight >= 2.2`).
class PfIcon extends StatelessWidget {
  const PfIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color,
    this.weight = 1.8,
  });

  final String name;
  final double size;
  final Color? color;
  final double weight;

  static IconData _data(String name, bool bold) {
    switch (name) {
      case 'house':
        return bold ? PhosphorIcons.houseBold : PhosphorIcons.house;
      case 'clock':
        return bold ? PhosphorIcons.clockBold : PhosphorIcons.clock;
      case 'calendar':
        return bold ? PhosphorIcons.calendarBold : PhosphorIcons.calendar;
      case 'folder':
        return bold ? PhosphorIcons.folderBold : PhosphorIcons.folder;
      case 'user':
        return bold ? PhosphorIcons.userBold : PhosphorIcons.user;
      case 'bell':
        return bold ? PhosphorIcons.bellBold : PhosphorIcons.bell;
      case 'camera':
        return bold ? PhosphorIcons.cameraBold : PhosphorIcons.camera;
      case 'qr':
        return bold ? PhosphorIcons.qrCodeBold : PhosphorIcons.qrCode;
      case 'pin':
        return bold ? PhosphorIcons.mapPinBold : PhosphorIcons.mapPin;
      case 'check':
        return bold ? PhosphorIcons.checkBold : PhosphorIcons.check;
      case 'checkCircle':
        return bold ? PhosphorIcons.checkCircleBold : PhosphorIcons.checkCircle;
      case 'x':
        return bold ? PhosphorIcons.xBold : PhosphorIcons.x;
      case 'chevronLeft':
        return bold ? PhosphorIcons.caretLeftBold : PhosphorIcons.caretLeft;
      case 'chevronRight':
        return bold ? PhosphorIcons.caretRightBold : PhosphorIcons.caretRight;
      case 'chevronDown':
        return bold ? PhosphorIcons.caretDownBold : PhosphorIcons.caretDown;
      case 'plus':
        return bold ? PhosphorIcons.plusBold : PhosphorIcons.plus;
      case 'upload':
        return bold ? PhosphorIcons.uploadSimpleBold : PhosphorIcons.uploadSimple;
      case 'refresh':
        return bold ? PhosphorIcons.arrowsClockwiseBold : PhosphorIcons.arrowsClockwise;
      case 'fingerprint':
        return bold ? PhosphorIcons.fingerprintBold : PhosphorIcons.fingerprint;
      case 'receipt':
        return bold ? PhosphorIcons.receiptBold : PhosphorIcons.receipt;
      case 'fileText':
        return bold ? PhosphorIcons.fileTextBold : PhosphorIcons.fileText;
      case 'shield':
        return bold ? PhosphorIcons.shieldCheckBold : PhosphorIcons.shieldCheck;
      case 'briefcase':
        return bold ? PhosphorIcons.briefcaseBold : PhosphorIcons.briefcase;
      case 'idCard':
        return bold ? PhosphorIcons.identificationCardBold : PhosphorIcons.identificationCard;
      case 'sun':
        return bold ? PhosphorIcons.sunBold : PhosphorIcons.sun;
      case 'arrowDown':
        return bold ? PhosphorIcons.arrowDownBold : PhosphorIcons.arrowDown;
      case 'arrowRight':
        return bold ? PhosphorIcons.arrowRightBold : PhosphorIcons.arrowRight;
      case 'search':
        return bold ? PhosphorIcons.magnifyingGlassBold : PhosphorIcons.magnifyingGlass;
      case 'gear':
        return bold ? PhosphorIcons.gearSixBold : PhosphorIcons.gearSix;
      case 'signOut':
        return bold ? PhosphorIcons.signOutBold : PhosphorIcons.signOut;
      case 'edit':
        return bold ? PhosphorIcons.pencilSimpleBold : PhosphorIcons.pencilSimple;
      case 'phone':
        return bold ? PhosphorIcons.phoneBold : PhosphorIcons.phone;
      case 'dots':
        return bold ? PhosphorIcons.dotsThreeBold : PhosphorIcons.dotsThree;
      case 'history':
        return bold ? PhosphorIcons.clockCounterClockwiseBold : PhosphorIcons.clockCounterClockwise;
      case 'wallet':
        return bold ? PhosphorIcons.walletBold : PhosphorIcons.wallet;
      case 'star':
        return bold ? PhosphorIcons.starBold : PhosphorIcons.star;
      case 'inbox':
        return bold ? PhosphorIcons.trayBold : PhosphorIcons.tray;
      default:
        return bold ? PhosphorIcons.questionBold : PhosphorIcons.question;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bold = weight >= 2.2;
    return Icon(
      _data(name, bold),
      size: size,
      color: color ?? IconTheme.of(context).color,
    );
  }
}
