import '../models/trip_history.dart';
import '../models/ticket.dart';
import '../models/pass.dart';
import '../models/app_notification.dart';

class MockHistorySeed {
  static List<TripHistoryItem> generateInitialTrips() {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month;

    return [
      TripHistoryItem(
        id: 'trip_01',
        routeNumber: '27A',
        lineId: 'line_27a',
        fromStop: 'Manjalpur Bus Stand',
        toStop: 'Vadodara Railway Station',
        busPlateNumber: 'GJ-06-AX-1011',
        timestamp: DateTime(year, month, 2, 8, 45),
        paymentType: TripPaymentType.ticket,
        farePaid: 27,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_02',
        routeNumber: '5',
        lineId: 'line_5',
        fromStop: 'Vadodara Railway Station',
        toStop: 'Manjalpur Bus Stand',
        busPlateNumber: 'GJ-06-BT-1123',
        timestamp: DateTime(year, month, 4, 18, 30),
        paymentType: TripPaymentType.ticket,
        farePaid: 18,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_03',
        routeNumber: '27',
        lineId: 'line_27',
        fromStop: 'Manjalpur Bus Stand',
        toStop: 'Alkapuri Circle',
        busPlateNumber: 'GJ-06-CR-1205',
        timestamp: DateTime(year, month, 5, 9, 15),
        paymentType: TripPaymentType.ticket,
        farePaid: 27,
        isAc: true,
      ),
      TripHistoryItem(
        id: 'trip_04',
        routeNumber: '12',
        lineId: 'line_12',
        fromStop: 'Gotri Water Tank',
        toStop: 'Vadodara Railway Station',
        busPlateNumber: 'GJ-06-EA-1342',
        timestamp: DateTime(year, month, 8, 10, 0),
        paymentType: TripPaymentType.pass,
        farePaid: 0,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_05',
        routeNumber: '4A',
        lineId: 'line_4a',
        fromStop: 'Vadodara Railway Station',
        toStop: 'Airport Terminal Departures',
        busPlateNumber: 'GJ-06-AZ-1088',
        timestamp: DateTime(year, month, 10, 14, 20),
        paymentType: TripPaymentType.ticket,
        farePaid: 35,
        isAc: true,
      ),
      TripHistoryItem(
        id: 'trip_06',
        routeNumber: '6',
        lineId: 'line_6',
        fromStop: 'Akota Garden',
        toStop: 'Sayajigunj Tower',
        busPlateNumber: 'GJ-06-CF-1199',
        timestamp: DateTime(year, month, 11, 11, 10),
        paymentType: TripPaymentType.pass,
        farePaid: 0,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_07',
        routeNumber: '25',
        lineId: 'line_25',
        fromStop: 'Waghodia Chowkdi',
        toStop: 'Vadodara Railway Station',
        busPlateNumber: 'GJ-06-EB-1412',
        timestamp: DateTime(year, month, 14, 8, 30),
        paymentType: TripPaymentType.pass,
        farePaid: 0,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_08',
        routeNumber: '1',
        lineId: 'line_1',
        fromStop: 'Makarpura Bus Terminal',
        toStop: 'Chhani Jakat Naka',
        busPlateNumber: 'GJ-06-AX-1018',
        timestamp: DateTime(year, month, 15, 17, 45),
        paymentType: TripPaymentType.ticket,
        farePaid: 45,
        isAc: true,
      ),
      TripHistoryItem(
        id: 'trip_09',
        routeNumber: '31',
        lineId: 'line_31',
        fromStop: 'Akota Garden',
        toStop: 'Vadodara Railway Station',
        busPlateNumber: 'GJ-06-EY-1510',
        timestamp: DateTime(year, month, 18, 9, 0),
        paymentType: TripPaymentType.pass,
        farePaid: 0,
        isAc: false,
      ),
      // Trip on day 18 also had a ticket trip in evening -> coral day (both ticket & pass!)
      TripHistoryItem(
        id: 'trip_10',
        routeNumber: '10',
        lineId: 'line_10',
        fromStop: 'Vadodara Railway Station',
        toStop: 'Parul University Main Gate',
        busPlateNumber: 'GJ-06-BZ-1277',
        timestamp: DateTime(year, month, 18, 19, 15),
        paymentType: TripPaymentType.ticket,
        farePaid: 55,
        isAc: true,
      ),
      TripHistoryItem(
        id: 'trip_11',
        routeNumber: '45B',
        lineId: 'line_45b',
        fromStop: 'Manjalpur Bus Stand',
        toStop: 'GMERS Gotri Hospital',
        busPlateNumber: 'GJ-06-CX-1335',
        timestamp: DateTime(year, month, 20, 13, 30),
        paymentType: TripPaymentType.pass,
        farePaid: 0,
        isAc: false,
      ),
      TripHistoryItem(
        id: 'trip_12',
        routeNumber: '27A',
        lineId: 'line_27a',
        fromStop: 'Alkapuri Circle',
        toStop: 'Manjalpur Bus Stand',
        busPlateNumber: 'GJ-06-AX-1011',
        timestamp: DateTime(year, month, 21, 16, 50),
        paymentType: TripPaymentType.ticket,
        farePaid: 27,
        isAc: false,
      ),
    ];
  }

  static List<Ticket> generateInitialTickets() {
    final now = DateTime.now();
    return [
      Ticket(
        id: 'VBB-${now.year}-${now.month.toString().padLeft(2, '0')}18-39201',
        passengerName: 'Priya Shah',
        fromStop: 'Vadodara Railway Station',
        toStop: 'Parul University Main Gate',
        routeNumber: '10',
        lineId: 'line_10',
        busPlateNumber: 'GJ-06-BZ-1277',
        busId: 'bus_042',
        isAc: true,
        passengerCount: 1,
        farePaid: 55,
        issuedAt: DateTime(now.year, now.month, 18, 19, 15),
        barcodeData: 'VBB10-39201',
        qrData: 'VBB-TICKET-line_10-bus_042-55',
        status: TicketStatus.completed,
      ),
    ];
  }

  static List<BusPass> generateInitialPasses() {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, 1);
    final endDate = startDate.add(const Duration(days: 45));

    return [
      BusPass(
        id: 'VBP-${now.year}-88219',
        passengerName: 'Priya Shah',
        phoneNumber: '+91 98250 12345',
        fromDestination: 'Manjalpur',
        toDestination: 'Vadodara Railway Station',
        isAc: false,
        durationDays: 45,
        startDate: startDate,
        endDate: endDate,
        isStudent: true,
        studentInstitute: 'MS University Vadodara',
        pricePaid: 580,
        qrData: 'VBP-PASS-88219-MANJALPUR-STATION',
        status: PassStatus.active,
      )
    ];
  }

  static List<AppNotification> generateInitialNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'notif_01',
        title: 'Pass Issued Successfully 🎉',
        body: 'Your 45-day Student Pass for Manjalpur ↔ Railway Station is now active.',
        timestamp: DateTime(now.year, now.month, 1, 9, 30),
        type: NotificationType.passIssued,
        isRead: true,
      ),
      AppNotification(
        id: 'notif_02',
        title: 'Ticket Confirmed',
        body: 'Ticket VBB-39201 confirmed for Route 10 to Parul University.',
        timestamp: DateTime(now.year, now.month, 18, 19, 15),
        type: NotificationType.ticketConfirmed,
        isRead: true,
      ),
      AppNotification(
        id: 'notif_03',
        title: 'Trip Completed',
        body: 'Hope you had a comfortable ride on Route 10!',
        timestamp: DateTime(now.year, now.month, 18, 20, 10),
        type: NotificationType.tripCompleted,
        isRead: false,
      ),
    ];
  }
}
