import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../controllers/geolocator_cubit.dart';
import '../controllers/geolocator_state.dart';
import '../core/worker.dart';

class StatusManagerPage extends StatefulWidget {
  const StatusManagerPage({super.key, required this.map});

  final Widget map;

  @override
  State<StatusManagerPage> createState() => _StatusManagerPageState();
}

class _StatusManagerPageState extends State<StatusManagerPage> {
  @override
  void initState() {
    unawaited(BlocProvider.of<GeolocatorCubit>(context).getStatus());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        child: BlocBuilder<GeolocatorCubit, GeolocatorState>(
          bloc: BlocProvider.of<GeolocatorCubit>(context),
          buildWhen: (previous, current) => previous.status != current.status,
          builder: (context, state) => switch (state.status) {
            Loading() => const Center(child: CircularProgressIndicator()),
            Success() => switch (state.status.value) {
              GeolocatorStatus.disabled => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Location service is disabled'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      BlocProvider.of<GeolocatorCubit>(context).goToSetting();
                    },
                    child: Text('Go to settings'),
                  ),
                ],
              ),
              GeolocatorStatus.denied => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Location permission is denied'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      BlocProvider.of<GeolocatorCubit>(
                        context,
                      ).requestPermission();
                    },
                    child: Text('Request permission'),
                  ),
                ],
              ),
              GeolocatorStatus.permanentlyDenied => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Location permission is permanently denied'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      BlocProvider.of<GeolocatorCubit>(
                        context,
                      ).goToAppSettings();
                    },
                    child: Text('Go to app settings'),
                  ),
                ],
              ),
              GeolocatorStatus.granted => widget.map,
              _ => Text('Status: ${state.status.value}'),
            },
            Error() => const Center(child: Text('An error occurred')),
          },
        ),
      ),
    );
  }
}
