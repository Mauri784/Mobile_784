import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';

import 'package:flutter_front/utils/global.colors.dart';
import 'package:flutter_front/features/professors/views/building.professors.view.dart';
import 'package:flutter_front/features/auth/controllers/auth_controller.dart';

class SearchProfessorView extends StatefulWidget {
  const SearchProfessorView({Key? key}) : super(key: key);

  @override
  State<SearchProfessorView> createState() => _SearchProfessorViewState();
}

class _SearchProfessorViewState extends State<SearchProfessorView> {
  final AuthController _authController = Get.find();
  final TextEditingController _searchController = TextEditingController();

  final Dio dio = Dio();

  List<Map<String, dynamic>> _buildings = [];
  List<Map<String, dynamic>> _filteredBuildings = [];
  @override
  void initState() {
    super.initState();
    _loadBuildings();
    _searchController.addListener(_filterBuildings);
  }

  Future<void> _loadBuildings() async {
    try {
      final buildingsResponse = await dio.get(
        "http://localhost:8000/edificios",
      );

      final professorsResponse = await dio.get(
        "http://localhost:8000/profesoresf",
      );

      final buildingsData = buildingsResponse.data;
      final professorsData = professorsResponse.data;

      List<Map<String, dynamic>> buildings = [];

      for (var building in buildingsData) {
        int count = professorsData
            .where((p) => p["id_building"] == building["id_building"])
            .length;

        buildings.add({
          "id": building["id_building"],
          "nombre": building["name_building"].toString(),
          "profesores": count.toString(),
        });
      }

      setState(() {
        _buildings = buildings;
        _filteredBuildings = buildings;
      });
    } catch (e) {
      print("ERROR CARGANDO EDIFICIOS: $e");
    }
  }

  void _filterBuildings() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredBuildings = _buildings
          .where(
            (building) => building["nombre"]!.toLowerCase().contains(query),
          )
          .toList();
    });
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
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          "Buscar Profesor",
          style: TextStyle(
            color: GlobalColors.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Buscar edificio...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: _filteredBuildings.length,
              itemBuilder: (context, index) {
                final building = _filteredBuildings[index];

                return ListTile(
                  leading: Icon(Icons.business),
                  title: Text(building["nombre"]!),
                  subtitle: Text("${building["profesores"]} profesores"),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BuildingProfessorsView(
                          buildingName: building["nombre"],
                          buildingId: building["id"],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
