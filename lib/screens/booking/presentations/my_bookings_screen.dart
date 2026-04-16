import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/booking_provider.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../widgets/booking_card.dart';
import '../widgets/booking_empty_state.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<BookingProvider>().loadUserBookings());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: theme.colorScheme.background,
        appBar: AppBar(
          title: Text(
            'MY BOOKINGS',
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              letterSpacing: 1.2,
              color: theme.textTheme.displayLarge?.color,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppTheme.accentColor,
            unselectedLabelColor: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey,
            indicatorColor: AppTheme.accentColor,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isDesktop ? 1000 : double.infinity),
            child: Stack(
              children: [
                Consumer<BookingProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.userBookings.isEmpty) {
                      return const Center(
                        child: SpinKitThreeBounce(color: AppTheme.accentColor, size: 32.0),
                      );
                    }

                    return TabBarView(
                      children: [
                        _buildBookingList(
                          context,
                          provider.userBookings.where((b) => b.status.toLowerCase() == 'pending' || b.status.toLowerCase() == 'upcoming').toList(),
                          'No upcoming bookings',
                          'Find your next luxury stay and it will appear here.',
                          Icons.calendar_today_outlined,
                        ),
                        _buildBookingList(
                          context,
                          provider.userBookings.where((b) => b.status.toLowerCase() == 'confirmed' || b.status.toLowerCase() == 'ongoing').toList(),
                          'No ongoing stays',
                          'When you check-in, your booking will move here.',
                          Icons.hotel_outlined,
                        ),
                        _buildBookingList(
                          context,
                          provider.userBookings.where((b) => b.status.toLowerCase() == 'completed' || b.status.toLowerCase() == 'paid').toList(),
                          'No completed bookings',
                          'Your past luxury experiences will be listed here.',
                          Icons.history_rounded,
                        ),
                        _buildBookingList(
                          context,
                          provider.userBookings.where((b) => b.status.toLowerCase() == 'cancelled' || b.status.toLowerCase() == 'failed').toList(),
                          'No cancelled bookings',
                          'Any bookings you cancel will appear in this section.',
                          Icons.cancel_outlined,
                        ),
                      ],
                    );
                  },
                ),
                if (_isProcessing)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(
                      child: SpinKitFadingCircle(color: AppTheme.accentColor, size: 50.0),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingList(
    BuildContext context,
    List<Booking> bookings,
    String emptyTitle,
    String emptyMessage,
    IconData emptyIcon,
  ) {
    final isDesktop = Responsive.isDesktop(context);
    
    if (bookings.isEmpty) {
      return BookingEmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<BookingProvider>().loadUserBookings(),
      color: AppTheme.accentColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (isDesktop || constraints.maxWidth > 800) {
            return GridView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: bookings.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: 220,
              ),
              itemBuilder: (context, index) {
                return BookingCard(booking: bookings[index]);
              },
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              return Dismissible(
                key: Key('booking_${booking.id}'),
                direction: (booking.status.toLowerCase() == 'cancelled' || booking.status.toLowerCase() == 'completed')
                    ? DismissDirection.endToStart
                    : DismissDirection.none,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 32),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delete_sweep_rounded, color: Colors.red.shade400, size: 32),
                      const Text('Remove', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
                confirmDismiss: (direction) async {
                  return await _showDeleteConfirmation(context);
                },
                onDismissed: (direction) async {
                  setState(() => _isProcessing = true);
                  try {
                    await context.read<BookingProvider>().deleteBooking(booking.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Booking removed from history'), behavior: SnackBarBehavior.floating),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _isProcessing = false);
                  }
                },
                child: BookingCard(booking: booking),
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    final theme = Theme.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        title: Text('Remove from History?', style: TextStyle(color: theme.textTheme.displayLarge?.color)),
        content: Text('This will permanently hide this booking from your history.', style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: Text(
              'CANCEL', 
              style: TextStyle(color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey)
            )
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );
  }
}
