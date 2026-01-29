import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const TodoApp());
}

// Todo Modeli
class Todo {
  final String id;
  String title;
  String description;
  DateTime? reminderDate;
  TimeOfDay? reminderTime;
  Priority priority;
  Category category;
  bool isCompleted;
  DateTime createdAt;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.reminderDate,
    this.reminderTime,
    this.priority = Priority.medium,
    this.category = Category.personal,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Todo copyWith({
    String? title,
    String? description,
    DateTime? reminderDate,
    TimeOfDay? reminderTime,
    Priority? priority,
    Category? category,
    bool? isCompleted,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminderDate: reminderDate ?? this.reminderDate,
      reminderTime: reminderTime ?? this.reminderTime,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}

// Oncelik Enum
enum Priority {
  low,
  medium,
  high,
  urgent;

  String get label {
    switch (this) {
      case Priority.low:
        return 'Dusuk';
      case Priority.medium:
        return 'Orta';
      case Priority.high:
        return 'Yuksek';
      case Priority.urgent:
        return 'Acil';
    }
  }

  Color get color {
    switch (this) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.blue;
      case Priority.high:
        return Colors.orange;
      case Priority.urgent:
        return Colors.red;
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.low:
        return Icons.arrow_downward;
      case Priority.medium:
        return Icons.remove;
      case Priority.high:
        return Icons.arrow_upward;
      case Priority.urgent:
        return Icons.priority_high;
    }
  }
}

// Kategori Enum
enum Category {
  personal,
  work,
  shopping,
  health,
  education,
  other;

  String get label {
    switch (this) {
      case Category.personal:
        return 'Kisisel';
      case Category.work:
        return 'Is';
      case Category.shopping:
        return 'Alisveris';
      case Category.health:
        return 'Saglik';
      case Category.education:
        return 'Egitim';
      case Category.other:
        return 'Diger';
    }
  }

  IconData get icon {
    switch (this) {
      case Category.personal:
        return Icons.person;
      case Category.work:
        return Icons.work;
      case Category.shopping:
        return Icons.shopping_cart;
      case Category.health:
        return Icons.favorite;
      case Category.education:
        return Icons.school;
      case Category.other:
        return Icons.more_horiz;
    }
  }

  Color get color {
    switch (this) {
      case Category.personal:
        return Colors.purple;
      case Category.work:
        return Colors.indigo;
      case Category.shopping:
        return Colors.teal;
      case Category.health:
        return Colors.pink;
      case Category.education:
        return Colors.amber;
      case Category.other:
        return Colors.grey;
    }
  }
}

// Ana Uygulama
class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gorev Yoneticisi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardTheme(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        cardTheme: const CardTheme(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const TodoListScreen(),
    );
  }
}

// Todo Liste Ekrani
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen>
    with SingleTickerProviderStateMixin {
  final List<Todo> _todos = [];
  Category? _selectedCategory;
  Priority? _selectedPriority;
  bool _showCompleted = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _addSampleTodos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addSampleTodos() {
    _todos.addAll([
      Todo(
        id: '1',
        title: 'Flutter projesini tamamla',
        description: 'Todo uygulamasini bitir ve test et',
        priority: Priority.high,
        category: Category.work,
        reminderDate: DateTime.now().add(const Duration(days: 1)),
        reminderTime: const TimeOfDay(hour: 10, minute: 0),
      ),
      Todo(
        id: '2',
        title: 'Market alisverisi',
        description: 'Sut, ekmek, yumurta, peynir',
        priority: Priority.medium,
        category: Category.shopping,
        reminderDate: DateTime.now().add(const Duration(hours: 3)),
        reminderTime: const TimeOfDay(hour: 18, minute: 30),
      ),
      Todo(
        id: '3',
        title: 'Spor yap',
        description: '30 dakika kosu, 20 dakika yoga',
        priority: Priority.low,
        category: Category.health,
      ),
    ]);
  }

  List<Todo> get _filteredTodos {
    return _todos.where((todo) {
      if (!_showCompleted && todo.isCompleted) return false;
      if (_selectedCategory != null && todo.category != _selectedCategory) {
        return false;
      }
      if (_selectedPriority != null && todo.priority != _selectedPriority) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return b.priority.index.compareTo(a.priority.index);
      });
  }

  List<Todo> get _todayTodos {
    final today = DateTime.now();
    return _filteredTodos.where((todo) {
      if (todo.reminderDate == null) return false;
      return todo.reminderDate!.year == today.year &&
          todo.reminderDate!.month == today.month &&
          todo.reminderDate!.day == today.day;
    }).toList();
  }

  List<Todo> get _upcomingTodos {
    final today = DateTime.now();
    return _filteredTodos.where((todo) {
      if (todo.reminderDate == null) return false;
      return todo.reminderDate!.isAfter(today);
    }).toList();
  }

  void _addTodo(Todo todo) {
    setState(() {
      _todos.add(todo);
    });
  }

  void _updateTodo(Todo updatedTodo) {
    setState(() {
      final index = _todos.indexWhere((t) => t.id == updatedTodo.id);
      if (index != -1) {
        _todos[index] = updatedTodo;
      }
    });
  }

  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((t) => t.id == id);
    });
  }

  void _toggleComplete(Todo todo) {
    setState(() {
      todo.isCompleted = !todo.isCompleted;
    });
  }

  void _showAddTodoDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TodoFormSheet(
        onSave: _addTodo,
      ),
    );
  }

  void _showEditTodoDialog(Todo todo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TodoFormSheet(
        todo: todo,
        onSave: _updateTodo,
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => FilterSheet(
        selectedCategory: _selectedCategory,
        selectedPriority: _selectedPriority,
        showCompleted: _showCompleted,
        onApply: (category, priority, showCompleted) {
          setState(() {
            _selectedCategory = category;
            _selectedPriority = priority;
            _showCompleted = showCompleted;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gorev Yoneticisi'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible:
                  _selectedCategory != null || _selectedPriority != null,
              child: const Icon(Icons.filter_list),
            ),
            onPressed: _showFilterDialog,
            tooltip: 'Filtrele',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tumu', icon: Icon(Icons.list)),
            Tab(text: 'Bugun', icon: Icon(Icons.today)),
            Tab(text: 'Yaklasan', icon: Icon(Icons.upcoming)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTodoList(_filteredTodos),
          _buildTodoList(_todayTodos),
          _buildTodoList(_upcomingTodos),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTodoDialog,
        icon: const Icon(Icons.add),
        label: const Text('Yeni Gorev'),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatCard(
              'Toplam',
              _todos.length.toString(),
              Icons.assignment,
              theme.colorScheme.primary,
            ),
            _buildStatCard(
              'Tamamlanan',
              _todos.where((t) => t.isCompleted).length.toString(),
              Icons.check_circle,
              Colors.green,
            ),
            _buildStatCard(
              'Bekleyen',
              _todos.where((t) => !t.isCompleted).length.toString(),
              Icons.pending,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(List<Todo> todos) {
    if (todos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Gorev bulunamadi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.5),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Yeni gorev eklemek icin + butonuna basin',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.4),
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];
        return TodoCard(
          todo: todo,
          onToggle: () => _toggleComplete(todo),
          onEdit: () => _showEditTodoDialog(todo),
          onDelete: () => _deleteTodo(todo.id),
        );
      },
    );
  }
}

// Todo Karti
class TodoCard extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: todo.priority.color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox
                Checkbox(
                  value: todo.isCompleted,
                  onChanged: (_) => onToggle(),
                  shape: const CircleBorder(),
                  activeColor: todo.priority.color,
                ),
                // Icerik
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Baslik
                      Text(
                        todo.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: todo.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: todo.isCompleted
                              ? theme.colorScheme.onSurface.withOpacity(0.5)
                              : null,
                        ),
                      ),
                      // Aciklama
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      // Etiketler
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          // Kategori
                          _buildChip(
                            todo.category.label,
                            todo.category.icon,
                            todo.category.color,
                          ),
                          // Oncelik
                          _buildChip(
                            todo.priority.label,
                            todo.priority.icon,
                            todo.priority.color,
                          ),
                          // Hatirlatici
                          if (todo.reminderDate != null)
                            _buildChip(
                              _formatDateTime(todo.reminderDate!, todo.reminderTime),
                              Icons.alarm,
                              theme.colorScheme.secondary,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date, TimeOfDay? time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    String dateStr;
    if (dateOnly == today) {
      dateStr = 'Bugun';
    } else if (dateOnly == tomorrow) {
      dateStr = 'Yarin';
    } else {
      dateStr = DateFormat('dd MMM', 'tr').format(date);
    }

    if (time != null) {
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$dateStr $hour:$minute';
    }

    return dateStr;
  }
}

// Todo Form Sheet
class TodoFormSheet extends StatefulWidget {
  final Todo? todo;
  final Function(Todo) onSave;

  const TodoFormSheet({
    super.key,
    this.todo,
    required this.onSave,
  });

  @override
  State<TodoFormSheet> createState() => _TodoFormSheetState();
}

class _TodoFormSheetState extends State<TodoFormSheet> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late Priority _priority;
  late Category _category;
  DateTime? _reminderDate;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.todo?.description ?? '');
    _priority = widget.todo?.priority ?? Priority.medium;
    _category = widget.todo?.category ?? Category.personal;
    _reminderDate = widget.todo?.reminderDate;
    _reminderTime = widget.todo?.reminderTime;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lutfen gorev basligi girin')),
      );
      return;
    }

    final todo = Todo(
      id: widget.todo?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      category: _category,
      reminderDate: _reminderDate,
      reminderTime: _reminderTime,
      isCompleted: widget.todo?.isCompleted ?? false,
      createdAt: widget.todo?.createdAt,
    );

    widget.onSave(todo);
    Navigator.pop(context);
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _reminderDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _reminderDate = date;
      });
    }
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        _reminderTime = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.todo != null;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Baslik
            Row(
              children: [
                Icon(
                  isEditing ? Icons.edit : Icons.add_task,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  isEditing ? 'Gorevi Duzenle' : 'Yeni Gorev',
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Gorev basligi
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Gorev Basligi',
                hintText: 'Gorev basligini girin',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Aciklama
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Aciklama (Opsiyonel)',
                hintText: 'Gorev aciklamasini girin',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),

            // Kategori
            Text('Kategori', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Category.values.map((category) {
                final isSelected = _category == category;
                return FilterChip(
                  selected: isSelected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(category.icon,
                          size: 16,
                          color: isSelected ? Colors.white : category.color),
                      const SizedBox(width: 4),
                      Text(category.label),
                    ],
                  ),
                  selectedColor: category.color,
                  checkmarkColor: Colors.white,
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Oncelik
            Text('Oncelik', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Priority.values.map((priority) {
                final isSelected = _priority == priority;
                return FilterChip(
                  selected: isSelected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(priority.icon,
                          size: 16,
                          color: isSelected ? Colors.white : priority.color),
                      const SizedBox(width: 4),
                      Text(priority.label),
                    ],
                  ),
                  selectedColor: priority.color,
                  checkmarkColor: Colors.white,
                  onSelected: (_) => setState(() => _priority = priority),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Hatirlatici
            Text('Hatirlatici', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      _reminderDate != null
                          ? DateFormat('dd MMM yyyy').format(_reminderDate!)
                          : 'Tarih Sec',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _reminderTime != null
                          ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                          : 'Saat Sec',
                    ),
                  ),
                ),
              ],
            ),
            if (_reminderDate != null || _reminderTime != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _reminderDate = null;
                    _reminderTime = null;
                  });
                },
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Hatirlaticiyi Kaldir'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
            const SizedBox(height: 24),

            // Kaydet butonu
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Guncelle' : 'Kaydet'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// Filtre Sheet
class FilterSheet extends StatefulWidget {
  final Category? selectedCategory;
  final Priority? selectedPriority;
  final bool showCompleted;
  final Function(Category?, Priority?, bool) onApply;

  const FilterSheet({
    super.key,
    this.selectedCategory,
    this.selectedPriority,
    required this.showCompleted,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late Category? _category;
  late Priority? _priority;
  late bool _showCompleted;

  @override
  void initState() {
    super.initState();
    _category = widget.selectedCategory;
    _priority = widget.selectedPriority;
    _showCompleted = widget.showCompleted;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.filter_list, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text('Filtrele', style: theme.textTheme.titleLarge),
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _category = null;
                    _priority = null;
                    _showCompleted = true;
                  });
                },
                child: const Text('Sifirla'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Kategori filtresi
          Text('Kategori', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Category.values.map((category) {
              final isSelected = _category == category;
              return FilterChip(
                selected: isSelected,
                label: Text(category.label),
                avatar: Icon(category.icon, size: 16, color: category.color),
                onSelected: (selected) {
                  setState(() {
                    _category = selected ? category : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Oncelik filtresi
          Text('Oncelik', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Priority.values.map((priority) {
              final isSelected = _priority == priority;
              return FilterChip(
                selected: isSelected,
                label: Text(priority.label),
                avatar: Icon(priority.icon, size: 16, color: priority.color),
                onSelected: (selected) {
                  setState(() {
                    _priority = selected ? priority : null;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Tamamlanan gorevleri goster
          SwitchListTile(
            title: const Text('Tamamlanan gorevleri goster'),
            value: _showCompleted,
            onChanged: (value) {
              setState(() {
                _showCompleted = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Uygula butonu
          FilledButton(
            onPressed: () {
              widget.onApply(_category, _priority, _showCompleted);
              Navigator.pop(context);
            },
            child: const Text('Uygula'),
          ),
        ],
      ),
    );
  }
}
