import 'package:contratos_mobile_prueba1/utils/dialog_util.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:contratos_mobile_prueba1/providers/registration_provider.dart';

//appbar de registro. mejorar luego, background color igual a appbar dashboard

class RegistroAppBar extends StatelessWidget implements PreferredSizeWidget {
  const RegistroAppBar({super.key});
  
  @override
  Widget build(BuildContext context) {
    print("[RegistroAppBar] build() called - Rebuilding AppBar");
    
    return Consumer<RegistrationProvider>(
      builder: (context, registrationProvider, child) {
        print("[RegistroAppBar] Consumer builder called - currentStep: ${registrationProvider.currentStep}");
        
        return AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFF0D47A1), // Color azul oscuro solicitado
          elevation: 0,
          titleSpacing: 16.0,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              //Volver
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  print("[RegistroAppBar] 🔙🔙🔙 BACK BUTTON PRESSED 🔙🔙🔙");
                  print("[RegistroAppBar] Current step BEFORE: ${registrationProvider.currentStep}");
                  registrationProvider.handleBackButton();
                  print("[RegistroAppBar] Current step AFTER: ${registrationProvider.currentStep}");
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.blue),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              //Cancelar
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  print("[RegistroAppBar] ❌❌❌ CANCEL BUTTON PRESSED ❌❌❌");
                  showCancelRegistrationDialog(context);
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.red),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
