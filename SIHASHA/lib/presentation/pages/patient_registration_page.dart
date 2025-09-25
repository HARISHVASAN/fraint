import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/patient_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/patient_model.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class PatientRegistrationPage extends StatefulWidget {
  const PatientRegistrationPage({super.key});

  @override
  State<PatientRegistrationPage> createState() => _PatientRegistrationPageState();
}

class _PatientRegistrationPageState extends State<PatientRegistrationPage> {
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();
  
  // Step 1: Personal Information
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _aadharController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _spouseNameController = TextEditingController();
  final _occupationController = TextEditingController();
  final _incomeController = TextEditingController();
  final _educationController = TextEditingController();
  
  // Step 2: Address Information
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  
  // Step 3: Health Information
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactNumberController = TextEditingController();
  
  // Step 4: Family & Maternal Health
  final _familyMembersController = TextEditingController();
  
  // Form state variables
  int _currentStep = 0;
  String _selectedGender = 'Male';
  String _selectedBloodGroup = 'Unknown';
  String _selectedEducationLevel = 'Primary';
  String _selectedIncomeLevel = 'Below 10,000';
  bool _isPregnant = false;
  bool _hasChildren = false;
  bool _hasDisability = false;
  DateTime? _expectedDeliveryDate;
  int _numberOfChildren = 0;
  bool _isLoading = false;
  
  // Health conditions
  List<String> _selectedDiseases = [];
  final List<String> _diseaseOptions = [
    'Diabetes',
    'Hypertension',
    'TB',
    'Heart Disease',
    'Asthma',
    'Arthritis',
    'Cancer',
    'Mental Health Issues',
    'Other'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _aadharController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _spouseNameController.dispose();
    _occupationController.dispose();
    _incomeController.dispose();
    _educationController.dispose();
    _villageController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _medicationsController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactNumberController.dispose();
    _familyMembersController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _registerPatient() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final patientProvider = Provider.of<PatientProvider>(context, listen: false);
      
      // Create comprehensive patient model
      final patient = PatientModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        phoneNumber: _phoneController.text.trim(),
        aadharNumber: _aadharController.text.trim(),
        address: '${_villageController.text.trim()}, ${_districtController.text.trim()}, ${_stateController.text.trim()} - ${_pincodeController.text.trim()}',
        village: _villageController.text.trim(),
        district: _districtController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
        bloodGroup: _selectedBloodGroup,
        allergies: [], // Can be added later
        chronicConditions: _selectedDiseases,
        emergencyContactName: _emergencyContactNameController.text.trim(),
        emergencyContactNumber: _emergencyContactNumberController.text.trim(),
        isPregnant: _isPregnant,
        expectedDeliveryDate: _expectedDeliveryDate,
        numberOfChildren: _numberOfChildren,
        hasChildren: _hasChildren,
        registeredBy: 'current_user', // TODO: Get actual user ID
        syncStatus: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        // Family Details
        fatherName: _fatherNameController.text.trim(),
        motherName: _motherNameController.text.trim(),
        spouseName: _spouseNameController.text.trim(),
        numberOfFamilyMembers: int.tryParse(_familyMembersController.text) ?? 0,
        // Socio-economic Details
        occupation: _occupationController.text.trim(),
        educationLevel: _selectedEducationLevel,
        incomeLevel: _selectedIncomeLevel,
        // Health Details
        height: double.tryParse(_heightController.text),
        weight: double.tryParse(_weightController.text),
        hasDisability: _hasDisability,
        currentMedications: _medicationsController.text.trim(),
        // Maternal/Child Health
        childrenImmunized: false, // Default value
        immunizationStatus: 'Not Applicable', // Default value
      );

      // Add patient using the provider
      final success = await patientProvider.addPatient(patient);
      
      if (success) {
        _showSuccessDialog(patient.id);
      } else {
        _showSnackBar('Failed to register patient. Please try again.');
      }
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccessDialog(String patientId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Success!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Patient Registered Successfully ✅',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text('Patient ID:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text(
                    patientId,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to previous page
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _nextStep() {
    if (_currentStep < 3) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text('Patient Registration'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Progress Bar
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Step ${_currentStep + 1} of 4',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Spacer(),
                    Text(
                      '${((_currentStep + 1) / 4 * 100).round()}% Complete',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_currentStep + 1) / 4,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ],
            ),
          ),
          
          // Form Content
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                children: [
                  _buildStep1(), // Personal Information
                  _buildStep2(), // Address Information
                  _buildStep3(), // Health Information
                  _buildStep4(), // Family & Maternal Health
                ],
              ),
            ),
          ),
          
          // Navigation Buttons
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousStep,
                      child: Text('Previous'),
                    ),
                  ),
                if (_currentStep > 0) SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: _currentStep == 3 ? 'Register Patient' : 'Next',
                    onPressed: _currentStep == 3 ? _registerPatient : _nextStep,
                    isLoading: _isLoading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Personal Information', Icons.person),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _nameController,
            label: 'Full Name *',
            hint: 'Enter patient\'s full name',
            validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _ageController,
                  label: 'Age *',
                  hint: 'Enter age',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty == true) return 'Age is required';
                    if (int.tryParse(value!) == null) return 'Enter valid age';
                    if (int.parse(value) < 0 || int.parse(value) > 120) return 'Enter valid age';
                    return null;
                  },
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gender *', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      ),
                      items: ['Male', 'Female', 'Other'].map((gender) {
                        return DropdownMenuItem(value: gender, child: Text(gender));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedGender = value!),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _phoneController,
            label: 'Mobile Number *',
            hint: 'Enter mobile number',
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value?.isEmpty == true) return 'Mobile number is required';
              if (value!.length != 10) return 'Enter valid 10-digit mobile number';
              return null;
            },
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _aadharController,
            label: 'Aadhar Number',
            hint: 'Enter Aadhar number (optional)',
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _fatherNameController,
            label: 'Father\'s Name',
            hint: 'Enter father\'s name',
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _motherNameController,
            label: 'Mother\'s Name',
            hint: 'Enter mother\'s name',
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _spouseNameController,
            label: 'Spouse\'s Name',
            hint: 'Enter spouse\'s name',
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _occupationController,
            label: 'Occupation',
            hint: 'Enter occupation',
          ),
          SizedBox(height: 16),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Education Level', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedEducationLevel,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                items: [
                  'Primary',
                  'Secondary',
                  'Higher Secondary',
                  'Graduate',
                  'Post Graduate',
                  'Illiterate'
                ].map((level) {
                  return DropdownMenuItem(value: level, child: Text(level));
                }).toList(),
                onChanged: (value) => setState(() => _selectedEducationLevel = value!),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Income Level', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedIncomeLevel,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                items: [
                  'Below 10,000',
                  '10,000 - 25,000',
                  '25,000 - 50,000',
                  '50,000 - 1,00,000',
                  'Above 1,00,000'
                ].map((level) {
                  return DropdownMenuItem(value: level, child: Text(level));
                }).toList(),
                onChanged: (value) => setState(() => _selectedIncomeLevel = value!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Address Information', Icons.location_on),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _villageController,
            label: 'Village/Town *',
            hint: 'Enter village or town name',
            validator: (value) => value?.isEmpty == true ? 'Village is required' : null,
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _districtController,
            label: 'District *',
            hint: 'Enter district name',
            validator: (value) => value?.isEmpty == true ? 'District is required' : null,
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _stateController,
            label: 'State *',
            hint: 'Enter state name',
            validator: (value) => value?.isEmpty == true ? 'State is required' : null,
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _pincodeController,
            label: 'Pincode *',
            hint: 'Enter pincode',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value?.isEmpty == true) return 'Pincode is required';
              if (value!.length != 6) return 'Enter valid 6-digit pincode';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Health Information', Icons.health_and_safety),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _heightController,
                  label: 'Height (cm)',
                  hint: 'Enter height',
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: CustomTextField(
                  controller: _weightController,
                  label: 'Weight (kg)',
                  hint: 'Enter weight',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Blood Group', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                items: [
                  'Unknown',
                  'A+',
                  'A-',
                  'B+',
                  'B-',
                  'AB+',
                  'AB-',
                  'O+',
                  'O-'
                ].map((group) {
                  return DropdownMenuItem(value: group, child: Text(group));
                }).toList(),
                onChanged: (value) => setState(() => _selectedBloodGroup = value!),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          Text('Existing Diseases', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _diseaseOptions.map((disease) {
              final isSelected = _selectedDiseases.contains(disease);
              return FilterChip(
                label: Text(disease),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedDiseases.add(disease);
                    } else {
                      _selectedDiseases.remove(disease);
                    }
                  });
                },
                selectedColor: AppColors.primary.withOpacity(0.2),
                checkmarkColor: AppColors.primary,
              );
            }).toList(),
          ),
          SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  title: Text('Has Disability'),
                  value: _hasDisability,
                  onChanged: (value) => setState(() => _hasDisability = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _medicationsController,
            label: 'Current Medications',
            hint: 'List current medications',
            maxLines: 3,
          ),
          SizedBox(height: 16),
          
          _buildSectionHeader('Emergency Contact', Icons.emergency),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _emergencyContactNameController,
            label: 'Emergency Contact Name',
            hint: 'Enter emergency contact name',
          ),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _emergencyContactNumberController,
            label: 'Emergency Contact Number',
            hint: 'Enter emergency contact number',
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Family & Maternal Health', Icons.family_restroom),
          SizedBox(height: 16),
          
          CustomTextField(
            controller: _familyMembersController,
            label: 'Number of Family Members',
            hint: 'Enter number of family members',
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 24),
          
          if (_selectedGender == 'Female') ...[
            _buildSectionHeader('Maternal Health', Icons.pregnant_woman),
            SizedBox(height: 16),
            
            CheckboxListTile(
              title: Text('Is Pregnant'),
              value: _isPregnant,
              onChanged: (value) => setState(() => _isPregnant = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            
            if (_isPregnant) ...[
              SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(Duration(days: 365)),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _expectedDeliveryDate = date);
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today),
                      SizedBox(width: 12),
                      Text(
                        _expectedDeliveryDate != null
                            ? 'Expected Delivery: ${_expectedDeliveryDate!.day}/${_expectedDeliveryDate!.month}/${_expectedDeliveryDate!.year}'
                            : 'Select Expected Delivery Date',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            SizedBox(height: 16),
            CheckboxListTile(
              title: Text('Has Children'),
              value: _hasChildren,
              onChanged: (value) => setState(() => _hasChildren = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            
            if (_hasChildren) ...[
              SizedBox(height: 16),
              CustomTextField(
                controller: TextEditingController(text: _numberOfChildren.toString()),
                label: 'Number of Children',
                hint: 'Enter number of children',
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  _numberOfChildren = int.tryParse(value) ?? 0;
                },
              ),
            ],
          ],
          
          SizedBox(height: 24),
          _buildSectionHeader('Review Information', Icons.checklist),
          SizedBox(height: 16),
          
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Summary:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Name: ${_nameController.text}'),
                Text('Age: ${_ageController.text} years'),
                Text('Gender: $_selectedGender'),
                Text('Phone: ${_phoneController.text}'),
                Text('Address: ${_villageController.text}, ${_districtController.text}'),
                if (_selectedDiseases.isNotEmpty)
                  Text('Diseases: ${_selectedDiseases.join(", ")}'),
                if (_selectedGender == 'Female' && _isPregnant)
                  Text('Pregnant: Yes'),
                if (_selectedGender == 'Female' && _hasChildren)
                  Text('Children: $_numberOfChildren'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}