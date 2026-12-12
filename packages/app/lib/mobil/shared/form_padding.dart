import 'package:flutter/material.dart';

/// Kaydırılan formların kenar boşluğu.
const formPadding = 16.0;

/// Form kenar boşluğu; altta sistem gezinme tuşları kadar daha fazla, en
/// alttaki düğme onların arkasında kalmasın (uygulama ekranı kenardan kenara
/// kaplıyor).
EdgeInsets scrollPadding(BuildContext context) =>
    const EdgeInsets.all(formPadding) +
    EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);
