import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/pet_provider.dart';
import '../models/pet.dart';

class PetProfileScreen extends ConsumerWidget {
  const PetProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petState = ref.watch(petProvider);
    final currentPet = ref.watch(currentPetProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ペット'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showAddPetDialog(context, ref),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: petState.when(
        data: (pets) {
          if (pets.isEmpty) {
            return const _EmptyPetsMessage();
          }

          return Column(
            children: [
              if (currentPet != null) _buildCurrentPetCard(context, currentPet),
              if (pets.length > 1) ...[
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'すべてのペット',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: pets.length,
                    itemBuilder: (context, index) {
                      final pet = pets[index];
                      final isSelected = currentPet?.id == pet.id;
                      
                      return _buildPetTile(
                        context,
                        ref,
                        pet,
                        isSelected: isSelected,
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _buildErrorMessage(context, ref, error),
      ),
    );
  }

  Widget _buildCurrentPetCard(BuildContext context, Pet pet) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: pet.photoPath != null
                        ? NetworkImage(pet.photoPath!)
                        : null,
                    child: pet.photoPath == null
                        ? const Icon(Icons.pets, size: 40, color: Colors.grey)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pet.breed,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '現在のペット',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildInfoGrid(context, pet),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoGrid(BuildContext context, Pet pet) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInfoItem(
                context,
                Icons.cake,
                '年齢',
                _getAgeText(pet),
              ),
            ),
            Expanded(
              child: _buildInfoItem(
                context,
                Icons.monitor_weight,
                '体重',
                '${pet.weight}kg',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildInfoItem(
                context,
                pet.gender == 'male' ? Icons.male : Icons.female,
                '性別',
                pet.gender == 'male' ? 'オス' : 'メス',
              ),
            ),
            Expanded(
              child: _buildInfoItem(
                context,
                Icons.calendar_today,
                '誕生日',
                DateFormat('M月d日').format(pet.birthday),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[600]),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetTile(
    BuildContext context,
    WidgetRef ref,
    Pet pet, {
    bool isSelected = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          backgroundImage: pet.photoPath != null
              ? NetworkImage(pet.photoPath!)
              : null,
          child: pet.photoPath == null
              ? const Icon(Icons.pets, color: Colors.grey)
              : null,
        ),
        title: Text(pet.name),
        subtitle: Text(pet.breed),
        trailing: isSelected
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).primaryColor,
              )
            : const Icon(Icons.arrow_forward_ios),
        onTap: () {
          ref.read(selectedPetProvider.notifier).state = pet;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${pet.name}を選択しました'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context, WidgetRef ref, dynamic error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'エラーが発生しました',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.red[400],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(petProvider.notifier).loadPets(),
              child: const Text('再試行'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ペットを追加'),
        content: const Text('新しいペットを追加しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddPetForm(context, ref);
            },
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  void _showAddPetForm(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: const _AddPetForm(),
      ),
    );
  }

  String _getAgeText(Pet pet) {
    final ageInMonths = pet.ageInMonths;
    final years = ageInMonths ~/ 12;
    final months = ageInMonths % 12;

    if (years == 0) {
      return '${months}ヶ月';
    } else if (months == 0) {
      return '${years}歳';
    } else {
      return '${years}歳${months}ヶ月';
    }
  }
}

class _AddPetForm extends ConsumerStatefulWidget {
  const _AddPetForm();

  @override
  ConsumerState<_AddPetForm> createState() => _AddPetFormState();
}

class _AddPetFormState extends ConsumerState<_AddPetForm> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  DateTime _birthday = DateTime.now();
  String _gender = 'male';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'ペット情報を入力',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: '名前',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _breedController,
          decoration: const InputDecoration(
            labelText: '犬種',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _weightController,
          decoration: const InputDecoration(
            labelText: '体重 (kg)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('性別: '),
            Radio<String>(
              value: 'male',
              groupValue: _gender,
              onChanged: (value) {
                setState(() {
                  _gender = value!;
                });
              },
            ),
            const Text('オス'),
            Radio<String>(
              value: 'female',
              groupValue: _gender,
              onChanged: (value) {
                setState(() {
                  _gender = value!;
                });
              },
            ),
            const Text('メス'),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: _savePet,
              child: const Text('保存'),
            ),
          ],
        ),
      ],
    );
  }

  void _savePet() async {
    if (_nameController.text.isEmpty ||
        _breedController.text.isEmpty ||
        _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('すべての項目を入力してください'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final pet = Pet(
      name: _nameController.text,
      breed: _breedController.text,
      birthday: _birthday,
      weight: double.parse(_weightController.text),
      gender: _gender,
    );

    try {
      await ref.read(petProvider.notifier).addPet(pet);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ペットを追加しました'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存に失敗しました: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    super.dispose();
  }
}

class _EmptyPetsMessage extends StatelessWidget {
  const _EmptyPetsMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pets,
              size: 100,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'ペットを追加しましょう',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              '右上の + ボタンから\n最初のペットを追加してください',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[500],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}