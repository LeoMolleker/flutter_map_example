import 'package:equatable/equatable.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/worker.dart';

enum GeolocatorStatus { granted, denied, disabled, permanentlyDenied }

class GeolocatorState extends Equatable {
  const GeolocatorState({
    this.status = const Loading(),
    this.position = const Loading(),
    this.currentPosition = const Loading(),
    this.markers = const [],
    this.polyline,
  });

  final Worker<GeolocatorStatus> status;
  final Worker<Position?> position;
  final Worker<Position?> currentPosition;
  final List<Marker> markers;
  final Polyline<LatLng>? polyline;

  GeolocatorState cleanPolyline(){
    return GeolocatorState(
      status: status,
      position: position,
      currentPosition: currentPosition,
      markers: markers,
      polyline: null,
    );
  }

  GeolocatorState copyWith({
    Worker<GeolocatorStatus>? status,
    Worker<Position?>? position,
    Worker<Position?>? currentPosition,
    List<Marker>? markers,
    Polyline<LatLng>? polyline,
  }) {
    return GeolocatorState(
      status: status ?? this.status,
      position: position ?? this.position,
      currentPosition: currentPosition ?? this.currentPosition,
      markers: markers ?? this.markers,
      polyline: polyline ?? this.polyline,
    );
  }

  @override
  // TODO: implement props
  List<Object?> get props => [status, position, currentPosition, markers, polyline];
}
