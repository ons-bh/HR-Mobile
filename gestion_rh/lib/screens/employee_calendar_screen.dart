import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../providers/chantier_provider.dart';
import '../providers/employee_provider.dart';
import '../models/pointage.dart';
import '../models/employee.dart';

class EmployeeCalendarScreen extends StatefulWidget {
  const EmployeeCalendarScreen({Key? key}) : super(key: key);

  @override
  State<EmployeeCalendarScreen> createState() => _EmployeeCalendarScreenState();
}

class _EmployeeCalendarScreenState extends State<EmployeeCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  Employee? _selectedEmployee;
  List<Employee> _employees = [];
  Map<DateTime, List<Pointage>> _pointagesMap = {};
  bool _isLoading = false;
  int _workingDays = 0;
  int _presentDays = 0;
  int _leaveDays = 0;
  int _absentDays = 0;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    // S'assurer que les locales sont initialisées
    initializeDateFormatting('fr_FR', null).then((_) {
      _loadEmployees();
    });
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
      await employeeProvider.initialize();
      setState(() {
        _employees = employeeProvider.employees;
        if (_employees.isNotEmpty && _selectedEmployee == null) {
          _selectedEmployee = _employees.first;
          _loadPointagesForMonth();
        }
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du chargement des employés: $error')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPointagesForMonth() async {
    if (_selectedEmployee == null) return;

    setState(() {
      _isLoading = true;
      _pointagesMap = {};
    });

    try {
      final chantierProvider = Provider.of<ChantierProvider>(context, listen: false);
      
      // Déterminer le premier et le dernier jour du mois
      final firstDay = DateTime(_focusedDay.year, _focusedDay.month, 1);
      final lastDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);
      
      // Réinitialiser les compteurs
      _workingDays = 0;
      _presentDays = 0;
      _leaveDays = 0;
      _absentDays = 0;

      // Pour chaque jour du mois
      for (int i = 0; i < lastDay.day; i++) {
        final date = DateTime(_focusedDay.year, _focusedDay.month, i + 1);
        
        // Ignorer les weekends (samedi et dimanche)
        if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
          continue;
        }
        
        _workingDays++;
        
        // Récupérer les pointages pour cette date
        try {
          final pointages = await chantierProvider.fetchPointagesForEmployee(
            employeeId: _selectedEmployee!.id,
            date: DateFormat('yyyy-MM-dd').format(date),
          );
          
          if (pointages.isNotEmpty) {
            _pointagesMap[date] = pointages;
            
            // Compter les différents statuts
            for (var pointage in pointages) {
              if (pointage.status == 'present') {
                _presentDays++;
              } else if (pointage.status == 'conge') {
                _leaveDays++;
              } else if (pointage.status == 'absent') {
                _absentDays++;
              }
            }
          } else {
            // Si pas de pointage, considérer comme absent
            _absentDays++;
          }
        } catch (error) {
          print('Erreur lors du chargement des pointages pour $date: $error');
        }
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du chargement des pointages: $error')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Déterminer la couleur de la cellule en fonction du statut
  Color _getCellColor(DateTime day) {
    // Ignorer les jours en dehors du mois actuel
    if (day.month != _focusedDay.month) {
      return Colors.grey.shade100;
    }
    
    // Weekends en gris clair
    if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
      return Colors.grey.shade200;
    }
    
    // Vérifier s'il y a des pointages pour ce jour
    final pointages = _pointagesMap[DateTime(day.year, day.month, day.day)] ?? [];
    
    if (pointages.isEmpty) {
      // Pas de pointage = absent
      return Colors.red.shade100;
    }
    
    // Déterminer le statut du jour
    for (var pointage in pointages) {
      if (pointage.status == 'present') {
        return Colors.green.shade100;
      } else if (pointage.status == 'conge') {
        return Colors.yellow.shade100;
      } else if (pointage.status == 'absent') {
        return Colors.red.shade100;
      }
    }
    
    // Par défaut
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendrier des Employés'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPointagesForMonth,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Sélecteur d'employé
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DropdownButtonFormField<Employee>(
                    decoration: const InputDecoration(
                      labelText: 'Sélectionner un employé',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedEmployee,
                    items: _employees.map((employee) {
                      return DropdownMenuItem<Employee>(
                        value: employee,
                        child: Text(employee.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedEmployee = value;
                      });
                      _loadPointagesForMonth();
                    },
                  ),
                ),
                
                // Calendrier
                TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,
                  selectedDayPredicate: (day) {
                    return isSameDay(_selectedDay, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                    _loadPointagesForMonth();
                  },
                  calendarBuilders: CalendarBuilders(
                    defaultBuilder: (context, day, focusedDay) {
                      return Container(
                        margin: const EdgeInsets.all(4.0),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _getCellColor(day),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          day.day.toString(),
                          style: const TextStyle(color: Colors.black),
                        ),
                      );
                    },
                  ),
                ),
                
                // Légende
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildLegendItem('Présent', Colors.green.shade100),
                      _buildLegendItem('Congé', Colors.yellow.shade100),
                      _buildLegendItem('Absent', Colors.red.shade100),
                      _buildLegendItem('Weekend', Colors.grey.shade200),
                    ],
                  ),
                ),
                
                // Statistiques
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Statistiques pour ${DateFormat.yMMMM('fr_FR').format(_focusedDay)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text('Jours ouvrables: $_workingDays'),
                          Text('Jours présent: $_presentDays'),
                          Text('Jours de congé: $_leaveDays'),
                          Text('Jours absent: $_absentDays'),
                          const SizedBox(height: 8),
                          Text(
                            'Jours à payer: ${_presentDays + _leaveDays}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}