import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app_new/domain/entities/supporter.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/support_cubit.dart';
import 'package:pharmacy_app_new/presentation/cubit/supplier_cubit/supporter_state.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/app_snackbar.dart';

class SupportersScreen extends StatefulWidget {
  const SupportersScreen({super.key});

  @override
  State<SupportersScreen> createState() => _SupportersScreenState();
}

class _SupportersScreenState extends State<SupportersScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    context.read<SupporterCubit>().loadSupporters();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    context.read<SupporterCubit>().filterSupporters(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الموردين"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showSupporterForm(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: Stack(
              children: [
                BlocBuilder<SupporterCubit, SupporterState>(
                  builder: (context, state) {
                    if (state is SupporterLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is SupporterLoaded) {
                      final supporters = state.supporters;
                      if (supporters.isEmpty) {
                        return const Center(child: Text("لا يوجد موردين"));
                      }
                      return ListView.builder(
                        itemCount: supporters.length,
                        itemBuilder: (_, index) => _buildSupporterTile(supporters[index]),
                      );
                    } else if (state is SupporterError) {
                      return Center(child: Text(state.message));
                    }
                    return const SizedBox();
                  },
                ),
                if (_isProcessing)
                  Container(
                    color: Colors.black45,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: "ابحث عن مورد...",
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildSupporterTile(Supporter supporter) {
    return ListTile(
      title: Text(supporter.name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: () => _showSupporterForm(supporter: supporter),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteSupporter(supporter),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSupporter(Supporter supporter) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: Text("هل أنت متأكد من حذف المورد ${supporter.name}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("حذف"),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      try {
        setState(() => _isProcessing = true);
        await context.read<SupporterCubit>().deleteSupporter(supporter.id!);
        AppSnackBar.success(context, "تم حذف المورد بنجاح");
        context.read<SupporterCubit>().loadSupporters();
      } catch (e) {
        AppSnackBar.error(context, "حدث خطأ أثناء الحذف");
      } finally {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showSupporterForm({Supporter? supporter}) {
    final nameController = TextEditingController(text: supporter?.name ?? "");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(supporter == null ? "إضافة مورد" : "تعديل مورد"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "اسم المورد"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("إلغاء"),
            ),
            ElevatedButton(
              onPressed: () async {
                final nameError = Validators.validateNotEmpty(nameController.text, "الاسم");
                if (nameError != null) {
                  AppSnackBar.error(context, nameError);
                  return;
                }

                final cubit = context.read<SupporterCubit>();
                final newSupporter = Supporter(
                  id: supporter?.id,
                  name: nameController.text.trim(),
                );

                try {
                  setState(() => _isProcessing = true);
                  if (supporter == null) {
                    await cubit.addSupporter(newSupporter);
                    AppSnackBar.success(context, "تم إضافة المورد بنجاح");
                  } else {
                    await cubit.updateSupporter(newSupporter);
                    AppSnackBar.success(context, "تم تعديل المورد بنجاح");
                  }
                  cubit.loadSupporters();
                  Navigator.pop(dialogContext);
                } catch (e) {
                  AppSnackBar.error(context, "حدث خطأ أثناء العملية");
                } finally {
                  setState(() => _isProcessing = false);
                }
              },
              child: const Text("حفظ"),
            ),
          ],
        ),
      ),
    );
  }
}
