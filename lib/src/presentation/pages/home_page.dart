import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_maps/src/presentation/controllers/geolocator_cubit.dart';
import 'package:flutter_maps/src/presentation/pages/markers_map.dart';
import 'package:flutter_maps/src/presentation/pages/status_manager_page.dart';

import 'real_time_location_map.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (context) => GeolocatorCubit(),
        child: Builder(
          builder: (builderContext) {
            return SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (newRouteContext) => BlocProvider.value(
                            value: BlocProvider.of<GeolocatorCubit>(
                              builderContext,
                            ),
                            child: StatusManagerPage(
                              map: RealTimeLocationMap(),
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text('Go to real time location map'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (newRouteContext) => BlocProvider.value(
                            value: BlocProvider.of<GeolocatorCubit>(
                              builderContext,
                            ),
                            child: StatusManagerPage(
                              map: MarkersMap(),
                            ),
                          ),
                        ),
                      );
                    },
                    child: Text('Go to markers map'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
