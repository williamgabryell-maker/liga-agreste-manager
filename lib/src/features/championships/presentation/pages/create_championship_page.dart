import 'package:flutter/material.dart';

import '../../../../core/ui/buttons/la_button.dart';
import '../../../../core/ui/inputs/la_text_field.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../../core/ui/cards/la_card.dart';

class CreateChampionshipPage extends StatelessWidget {
  const CreateChampionshipPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo Campeonato')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: LaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Informações básicas', style: AppTextStyles.title),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Nome do campeonato'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Modalidade'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Categoria'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Cidade'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Estado'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Local principal'),
                const SizedBox(height: 16),
                Text('Datas', style: AppTextStyles.title),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Data de início'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Data de término'),
                const SizedBox(height: 16),
                Text('Competição', style: AppTextStyles.title),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Quantidade de equipes'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Formato inicial da competição'),
                const SizedBox(height: 16),
                Text('Outros', style: AppTextStyles.title),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Valor da inscrição'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Premiação'),
                const SizedBox(height: 12),
                const LaTextField(labelText: 'Descrição'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LaButton(
                        label: 'Salvar Campeonato',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Campeonato salvo (mock)'),
                            ),
                          );
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
