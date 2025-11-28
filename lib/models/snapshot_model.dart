// Company: AppifyRetail.
// Author: Kiran
// Version: 1.0
// Date: 2024-11-10

// Description:
// The SnapshotModel class represents a response containing a status code, name, message, and additional data.
// It helps in handling and storing information received from an API or service.

// Modifications:



class SnapshotModel {
    int statusCode;
    String name;
    String message;
    dynamic data;

    SnapshotModel({
        required this.statusCode,
        required this.name,
        required this.message,
        required this.data,
    });

    factory SnapshotModel.fromJson( json) => SnapshotModel(
        statusCode: json["statusCode"],
        name: json["name"],
        message: json["message"],
        data: json["data"],
    );

}

