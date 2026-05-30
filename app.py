from flask import Flask, render_template, request, redirect, url_for, jsonify, session
from flask_sqlalchemy import SQLAlchemy
from flask_login import LoginManager, UserMixin, login_user, logout_user, login_required, current_user
from werkzeug.security import generate_password_hash, check_password_hash
from datetime import datetime, timedelta, timezone
IST = timezone(timedelta(hours=5, minutes=30))

def to_ist(dt):
    if dt is None:
        return None
    # If naive, assume it's UTC (as it was stored previously)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(IST)

from functools import wraps
import os
import random
import string

app = Flask(__name__)
app.config['SECRET_KEY'] = 'parksmart_davanagere_secret_2024'
app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///parksmart.db'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

db = SQLAlchemy(app)
login_manager = LoginManager(app)
login_manager.login_view = 'login'

# ─── MODELS ───────────────────────────────────────────────────────────────────

class User(UserMixin, db.Model):
    __tablename__ = 'users'
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True, nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    phone = db.Column(db.String(15), nullable=False)
    password_hash = db.Column(db.String(256), nullable=False)
    is_admin = db.Column(db.Boolean, default=False)
    created_at = db.Column(db.DateTime, default=lambda: datetime.now(timezone.utc))
    bookings = db.relationship('Booking', backref='user', lazy=True)
    payments = db.relationship('Payment', backref='user', lazy=True)

class Location(db.Model):
    __tablename__ = 'locations'
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    zone = db.Column(db.String(20), nullable=False)
    address = db.Column(db.String(200), nullable=False)
    total_slots = db.Column(db.Integer, default=10)
    slots = db.relationship('Slot', backref='location', lazy=True)

class Slot(db.Model):
    __tablename__ = 'slots'
    id = db.Column(db.Integer, primary_key=True)
    location_id = db.Column(db.Integer, db.ForeignKey('locations.id'), nullable=False)
    slot_number = db.Column(db.String(10), nullable=False)
    vehicle_type = db.Column(db.String(10), nullable=False)
    status = db.Column(db.String(20), default='available')
    current_booking_id = db.Column(db.Integer, nullable=True)
    bookings = db.relationship('Booking', backref='slot', lazy=True)

class Booking(db.Model):
    __tablename__ = 'bookings'
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    slot_id = db.Column(db.Integer, db.ForeignKey('slots.id'), nullable=False)
    vehicle_number = db.Column(db.String(20), nullable=False)
    start_time = db.Column(db.DateTime, default=lambda: datetime.now(timezone.utc))
    duration_hours = db.Column(db.Integer, nullable=False)
    end_time = db.Column(db.DateTime, nullable=False)
    status = db.Column(db.String(20), default='Booked')
    total_amount = db.Column(db.Float, nullable=False)
    created_at = db.Column(db.DateTime, default=lambda: datetime.now(timezone.utc))
    payment = db.relationship('Payment', backref='booking', uselist=False, lazy=True)

class Payment(db.Model):
    __tablename__ = 'payments'
    id = db.Column(db.Integer, primary_key=True)
    booking_id = db.Column(db.Integer, db.ForeignKey('bookings.id'), nullable=False)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    amount = db.Column(db.Float, nullable=False)
    payment_time = db.Column(db.DateTime, default=lambda: datetime.now(timezone.utc))
    upi_ref = db.Column(db.String(30), nullable=False)
    status = db.Column(db.String(20), default='Paid')

@login_manager.user_loader
def load_user(user_id):
    return db.session.get(User, int(user_id))

def admin_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if not current_user.is_authenticated or not current_user.is_admin:
            return jsonify({'error': 'Admin access required'}), 403
        return f(*args, **kwargs)
    return decorated

def gen_upi_ref():
    return 'UPI' + ''.join(random.choices(string.digits, k=10))

def calc_price(vehicle_type, hours):
    if vehicle_type == 'Bike':
        rate, cap = 20, 180
    else:
        rate, cap = 40, 350
    return min(rate * hours, cap)

# ─── SEED DATA ────────────────────────────────────────────────────────────────

LOCATIONS_DATA = [
    ("Jalinagar", "North", "Jalinagar Main Road, Davanagere"),
    ("MCC B Block", "North", "MCC B Block, Davanagere"),
    ("Nittuvalli", "North", "Nittuvalli Cross, Davanagere"),
    ("Hadadi Road", "North", "Hadadi Road, Davanagere"),
    ("Anagodu", "North", "Anagodu, Davanagere"),
    ("Kelageri", "North", "Kelageri, Davanagere"),
    ("Avaragere", "North", "Avaragere, Davanagere"),
    ("PJ Extension", "South", "PJ Extension, Davanagere"),
    ("Kondajji", "South", "Kondajji, Davanagere"),
    ("Bathi", "South", "Bathi, Davanagere"),
    ("Harihara Road", "South", "Harihara Road, Davanagere"),
    ("Lokikere Road", "South", "Lokikere Road, Davanagere"),
    ("Saraswathipuram", "South", "Saraswathipuram, Davanagere"),
    ("Vidyanagar", "South", "Vidyanagar, Davanagere"),
    ("Vinobanagar", "South", "Vinobanagar, Davanagere"),
    ("P J Extension 2", "East", "P J Extension 2nd Stage, Davanagere"),
    ("Beside Bapuji Hospital", "East", "Near Bapuji Hospital, Davanagere"),
    ("Karur", "East", "Karur, Davanagere"),
    ("Mallandur", "East", "Mallandur, Davanagere"),
    ("Doddabathi", "East", "Doddabathi, Davanagere"),
    ("Shamnur Road", "East", "Shamnur Road, Davanagere"),
    ("Vinoba Nagar Layout", "East", "Vinoba Nagar Layout, Davanagere"),
    ("Bhavani Nagar", "East", "Bhavani Nagar, Davanagere"),
    ("Magadi Road", "West", "Magadi Road, Davanagere"),
    ("K R Road", "West", "K R Road, Davanagere"),
    ("Bus Stand Area", "West", "Near KSRTC Bus Stand, Davanagere"),
    ("City Market", "West", "City Market, Davanagere"),
    ("Mandipet", "West", "Mandipet, Davanagere"),
    ("Arilkatte", "West", "Arilkatte, Davanagere"),
    ("Taralabalu Badavane", "West", "Taralabalu Badavane, Davanagere"),
]

def seed_database():
    if Location.query.count() > 0:
        return

    # Admin user
    if not User.query.filter_by(username='admin').first():
        admin = User(
            username='admin',
            email='admin@parksmart.com',
            phone='9999999999',
            password_hash=generate_password_hash('admin123'),
            is_admin=True
        )
        db.session.add(admin)

    # Locations Seeding
    if Location.query.count() == 0:
        for name, zone, address in LOCATIONS_DATA:
            loc = Location(name=name, zone=zone, address=address, total_slots=10)
            db.session.add(loc)
            db.session.flush()
            for i in range(1, 6):
                db.session.add(Slot(location_id=loc.id, slot_number=f'C{i}', vehicle_type='Car', status='available'))
                db.session.add(Slot(location_id=loc.id, slot_number=f'B{i}', vehicle_type='Bike', status='available'))
    
    db.session.commit()

# ─── ROUTES ───────────────────────────────────────────────────────────────────

@app.route('/')
def index():
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        data = request.get_json() or request.form
        username = data.get('username', '').strip()
        password = data.get('password', '').strip()
        user = User.query.filter_by(username=username).first()
        if user and check_password_hash(user.password_hash, password):
            login_user(user)
            if request.is_json:
                return jsonify({'success': True, 'is_admin': user.is_admin,
                                'redirect': url_for('admin_dashboard') if user.is_admin else url_for('user_dashboard')})
            return redirect(url_for('admin_dashboard') if user.is_admin else url_for('user_dashboard'))
        if request.is_json:
            return jsonify({'success': False, 'error': 'Invalid credentials'}), 401
        return render_template('login.html', error='Invalid credentials')
    return render_template('login.html')

@app.route('/register', methods=['GET', 'POST'])
def register():
    if request.method == 'POST':
        data = request.get_json() or request.form
        username = data.get('username', '').strip()
        email = data.get('email', '').strip()
        phone = data.get('phone', '').strip()
        password = data.get('password', '').strip()
        if User.query.filter_by(username=username).first():
            if request.is_json:
                return jsonify({'success': False, 'error': 'Username already exists'}), 400
            return render_template('register.html', error='Username already exists')
        if User.query.filter_by(email=email).first():
            if request.is_json:
                return jsonify({'success': False, 'error': 'Email already registered'}), 400
            return render_template('register.html', error='Email already registered')
        user = User(username=username, email=email, phone=phone,
                    password_hash=generate_password_hash(password))
        db.session.add(user)
        db.session.commit()
        if request.is_json:
            return jsonify({'success': True, 'redirect': url_for('login')})
        return redirect(url_for('login'))
    return render_template('register.html')

@app.route('/logout')
@login_required
def logout():
    logout_user()
    return redirect(url_for('login'))

@app.route('/user/dashboard')
@login_required
def user_dashboard():
    if current_user.is_admin:
        return redirect(url_for('admin_dashboard'))
    return render_template('user_dashboard.html', user=current_user)

@app.route('/admin/dashboard')
@login_required
def admin_dashboard():
    if not current_user.is_admin:
        return redirect(url_for('user_dashboard'))
    return render_template('admin_dashboard.html', user=current_user)

# ─── USER APIs ────────────────────────────────────────────────────────────────

@app.route('/api/search_slots', methods=['POST'])
@login_required
def search_slots():
    data = request.get_json()
    zone = data.get('zone', '')
    search = data.get('search', '').strip().lower()
    vehicle_type = data.get('vehicle_type', 'Car')

    query = Location.query
    if zone and zone != 'All':
        query = query.filter_by(zone=zone)
    if search:
        query = query.filter(Location.name.ilike(f'%{search}%'))
    locations = query.all()

    result = []
    for loc in locations:
        slots = Slot.query.filter_by(location_id=loc.id, vehicle_type=vehicle_type).all()
        avail = sum(1 for s in slots if s.status == 'available')
        slot_list = [{'id': s.id, 'number': s.slot_number,
                      'status': s.status, 'vehicle_type': s.vehicle_type} for s in slots]
        result.append({
            'id': loc.id, 'name': loc.name, 'zone': loc.zone,
            'address': loc.address, 'available': avail,
            'total': len(slots), 'slots': slot_list
        })
    return jsonify(result)

@app.route('/api/book_slot', methods=['POST'])
@login_required
def book_slot():
    data = request.get_json()
    slot_id = data.get('slot_id')
    duration = int(data.get('duration_hours', 1))
    vehicle_number = data.get('vehicle_number', '').strip().upper()
    upi_pin = data.get('upi_pin', '')

    slot = db.session.get(Slot, slot_id)
    if not slot or slot.status != 'available':
        return jsonify({'success': False, 'error': 'Slot not available'}), 400

    amount = calc_price(slot.vehicle_type, duration)
    now = datetime.now(IST)
    booking = Booking(
        user_id=current_user.id, slot_id=slot.id,
        vehicle_number=vehicle_number, start_time=now,
        duration_hours=duration, end_time=now + timedelta(hours=duration),
        status='Booked', total_amount=amount
    )
    db.session.add(booking)
    db.session.flush()

    slot.status = 'booked'
    slot.current_booking_id = booking.id

    upi_ref = gen_upi_ref()
    payment = Payment(booking_id=booking.id, user_id=current_user.id,
                      amount=amount, upi_ref=upi_ref, status='Paid')
    db.session.add(payment)
    db.session.commit()

    return jsonify({
        'success': True,
        'booking_id': booking.id,
        'upi_ref': upi_ref,
        'amount': amount,
        'slot_number': slot.slot_number,
        'location': slot.location.name
    })

@app.route('/api/cancel_request', methods=['POST'])
@login_required
def cancel_request():
    data = request.get_json()
    booking_id = data.get('booking_id')
    booking = Booking.query.filter_by(id=booking_id, user_id=current_user.id).first()
    if not booking or booking.status != 'Booked':
        return jsonify({'success': False, 'error': 'Invalid booking'}), 400
    booking.status = 'Requested'
    db.session.commit()
    return jsonify({'success': True})

@app.route('/api/user/bookings')
@login_required
def user_bookings():
    bookings = Booking.query.filter_by(user_id=current_user.id).order_by(Booking.created_at.desc()).all()
    result = []
    for b in bookings:
        result.append({
            'id': b.id,
            'location': b.slot.location.name,
            'slot_number': b.slot.slot_number,
            'vehicle_number': b.vehicle_number,
            'duration_hours': b.duration_hours,
            'amount': b.total_amount,
            'status': b.status,
            'start_time': to_ist(b.start_time).strftime('%d %b %Y %H:%M'),
            'upi_ref': b.payment.upi_ref if b.payment else '',
            'payment_status': b.payment.status if b.payment else ''
        })
    return jsonify(result)

@app.route('/api/user/stats')
@login_required
def user_stats():
    total_locs = Location.query.count()
    total_avail = Slot.query.filter_by(status='available').count()
    total_booked = Slot.query.filter_by(status='booked').count()
    my_active = Booking.query.filter_by(user_id=current_user.id, status='Booked').count()
    return jsonify({
        'total_locations': total_locs,
        'available_slots': total_avail,
        'booked_slots': total_booked,
        'my_active': my_active
    })

# ─── ADMIN APIs ───────────────────────────────────────────────────────────────

@app.route('/api/admin/stats')
@login_required
@admin_required
def admin_stats():
    total_slots = Slot.query.count()
    avail = Slot.query.filter_by(status='available').count()
    booked = total_slots - avail
    occupancy = round((booked / total_slots * 100), 1) if total_slots else 0
    today = datetime.now(IST).date()
    today_payments = Payment.query.filter(
        db.func.date(Payment.payment_time) == today,
        Payment.status == 'Paid'
    ).all()
    today_earnings = sum(p.amount for p in today_payments)
    active_bookings = Booking.query.filter_by(status='Booked').count()
    return jsonify({
        'occupancy_rate': occupancy,
        'available_slots': avail,
        'today_earnings': today_earnings,
        'active_bookings': active_bookings,
        'total_slots': total_slots,
        'booked_slots': booked
    })

@app.route('/api/admin/weekly_bookings')
@login_required
@admin_required
def weekly_bookings():
    result = {}
    zones = ['North', 'South', 'East', 'West']
    for i in range(6, -1, -1):
        day = datetime.now(IST).date() - timedelta(days=i)
        label = day.strftime('%d %b')
        result[label] = {z: 0 for z in zones}
        bookings = Booking.query.filter(db.func.date(Booking.created_at) == day).all()
        for b in bookings:
            zone = b.slot.location.zone
            if zone in result[label]:
                result[label][zone] += 1
    return jsonify(result)

@app.route('/api/admin/zone_stats')
@login_required
@admin_required
def zone_stats():
    zones = ['North', 'South', 'East', 'West']
    result = []
    for zone in zones:
        locs = Location.query.filter_by(zone=zone).all()
        loc_ids = [l.id for l in locs]
        total = Slot.query.filter(Slot.location_id.in_(loc_ids)).count()
        avail = Slot.query.filter(Slot.location_id.in_(loc_ids), Slot.status == 'available').count()
        booked = total - avail
        occ = round(booked / total * 100, 1) if total else 0
        result.append({'zone': zone, 'total': total, 'available': avail,
                       'booked': booked, 'occupancy': occ})
    return jsonify(result)

@app.route('/api/admin/users')
@login_required
@admin_required
def admin_users():
    users = User.query.filter_by(is_admin=False).all()
    result = []
    for u in users:
        bookings = Booking.query.filter_by(user_id=u.id).all()
        total_paid = sum(b.total_amount for b in bookings if b.status in ('Booked', 'Requested', 'Denied'))
        vehicles = list(set(b.vehicle_number for b in bookings))
        result.append({
            'id': u.id, 'username': u.username, 'email': u.email,
            'phone': u.phone, 'total_bookings': len(bookings),
            'total_paid': total_paid, 'vehicles': vehicles,
            'joined': to_ist(u.created_at).strftime('%d %b %Y')
        })
    return jsonify(result)

@app.route('/api/admin/cancellation_requests')
@login_required
@admin_required
def cancellation_requests():
    bookings = Booking.query.filter_by(status='Requested').all()
    result = []
    for b in bookings:
        result.append({
            'id': b.id,
            'username': b.user.username,
            'email': b.user.email,
            'phone': b.user.phone,
            'location': b.slot.location.name,
            'slot_number': b.slot.slot_number,
            'vehicle_number': b.vehicle_number,
            'amount': b.total_amount,
            'refund_amount': round(b.total_amount * 0.5, 2),
            'created_at': to_ist(b.created_at).strftime('%d %b %Y %H:%M')
        })
    return jsonify(result)

@app.route('/api/admin/handle_cancellation', methods=['POST'])
@login_required
@admin_required
def handle_cancellation():
    data = request.get_json()
    booking_id = data.get('booking_id')
    action = data.get('action')  # 'accept' or 'deny'
    booking = db.session.get(Booking, booking_id)
    if not booking or booking.status != 'Requested':
        return jsonify({'success': False, 'error': 'Invalid request'}), 400

    if action == 'accept':
        refund = round(booking.total_amount * 0.5, 2)
        booking.status = 'Refunded'
        slot = booking.slot
        slot.status = 'available'
        slot.current_booking_id = None
        if booking.payment:
            booking.payment.status = 'Refunded'
            booking.payment.amount = refund
    elif action == 'deny':
        booking.status = 'Denied'
    else:
        return jsonify({'success': False, 'error': 'Invalid action'}), 400

    db.session.commit()
    return jsonify({'success': True, 'status': booking.status})

@app.route('/api/admin/all_bookings')
@login_required
@admin_required
def all_bookings():
    bookings = Booking.query.order_by(Booking.created_at.desc()).all()
    result = []
    for b in bookings:
        result.append({
            'id': b.id,
            'username': b.user.username,
            'location': b.slot.location.name,
            'slot_number': b.slot.slot_number,
            'vehicle_number': b.vehicle_number,
            'duration_hours': b.duration_hours,
            'amount': b.total_amount,
            'status': b.status,
            'start_time': to_ist(b.start_time).strftime('%d %b %Y %H:%M'),
            'upi_ref': b.payment.upi_ref if b.payment else ''
        })
    return jsonify(result)

@app.route('/api/admin/all_payments')
@login_required
@admin_required
def all_payments():
    payments = Payment.query.order_by(Payment.payment_time.desc()).all()
    result = []
    for p in payments:
        result.append({
            'id': p.id,
            'booking_id': p.booking_id,
            'username': p.user.username,
            'amount': p.amount,
            'upi_ref': p.upi_ref,
            'payment_time': to_ist(p.payment_time).strftime('%d %b %Y %H:%M'),
            'status': p.status
        })
    return jsonify(result)

# ─── MAIN ─────────────────────────────────────────────────────────────────────

if __name__ == '__main__':
    with app.app_context():
        db.create_all()
        seed_database()
    app.run(debug=True, port=5000)
