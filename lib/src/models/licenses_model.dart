import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:licenses/core/errors/exceptions.dart';
import 'package:licenses/src/clean_features/entities/license_entity.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:nanoid/nanoid.dart';

class LicensesModel {

  FirebaseFirestore firestore;

  LicensesModel({
    required this.firestore
  });

  Future<SystemEntity> addSystem(String name) async {

    try {
      return firestore.runTransaction((transaction) async {
        final ref = firestore.collection("systems");
        final query = await ref
            .where("name", isEqualTo: name)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          throw AppException('El sistema ya existe');
        }

        DocumentReference newDoc = ref.doc();

        transaction.set(newDoc, {"name": name});

        return SystemEntity(id: newDoc.id, name: name);
      },);
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

  Future<void> deleteSystem(String id) async {

    try {
      final CollectionReference colRef = firestore.collection("systems");
      final DocumentReference docRef = colRef.doc(id);
      await docRef.delete();
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

  Future<List<SystemEntity>> getSystems() async {

    try {
      CollectionReference colRef = firestore.collection("systems");
      QuerySnapshot querySnap = await colRef.limit(15).get();
      List<QueryDocumentSnapshot> docSnaps = querySnap.docs;
      return docSnaps.map((e) => SystemEntity.fromJson(e.id, e.data()),).toList();
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

  // Licencias
  Future<List<LicenseEntity>> searchLicense(String license) async {

    try {
      CollectionReference colRef = firestore.collection("licenses");
      QuerySnapshot querySnap = await colRef.limit(15).where("license", isEqualTo: license).limit(1).get();
      List<QueryDocumentSnapshot> docSnaps = querySnap.docs;
      return docSnaps.map((e) => LicenseEntity.fromJson(e.id, e.data()),).toList();
    } catch (e) {
      print(e);
      throw AppException("Error no implementado");
    }

  }

  Future<List<LicenseEntity>> getlicenses() async {

    try {
      CollectionReference colRef = firestore.collection("licenses");
      QuerySnapshot querySnap = await colRef.limit(15).get();
      List<QueryDocumentSnapshot> docSnaps = querySnap.docs;
      return docSnaps.map((e) => LicenseEntity.fromJson(e.id, e.data()),).toList();
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

  Future<LicenseEntity> addLicense(AddNewLicenseInput input) async {

    try {
      const String alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final String license = customAlphabet(alphabet, 16);

      return firestore.runTransaction((transaction) async {
        final ref = firestore.collection("licenses");
        final query = await ref
            .where("license", isEqualTo: license)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          throw AppException('La licencia ya existe');
        }

        DocumentReference newDoc = ref.doc(license);

        transaction.set(newDoc, input.toFirestore(license));

        return LicenseEntity(
          id: newDoc.id,
          url: input.url,
          responsablePersonName: input.responsablePersonName,
          system: input.system.name,
          company: input.company,
          license: license,
          status: false,
          limit: input.limit,
          uses: 0
        );
      },);
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }

  Future<void> deleteLicense(String id) async {

    try {
      final CollectionReference colRef = firestore.collection("licenses");
      final DocumentReference docRef = colRef.doc(id);
      await docRef.delete();
    } catch (e) {
      throw AppException("Error no implementado");
    }

  }




}