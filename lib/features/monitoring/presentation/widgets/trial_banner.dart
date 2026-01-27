import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_bloc.dart';
import 'package:personal_finance/features/monitoring/presentation/bloc/license/license_state.dart';

class TrialBanner extends StatelessWidget {
  const TrialBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LicenseBloc, LicenseState>(
      builder: (context, state) {
        // [MODIFICACIÓN FASE FREE] Ocultamos el banner siempre
        if (state is LicenseLoaded) {
          return const SizedBox.shrink();
        }
        return const SizedBox.shrink();
      },
    );
  }
}
