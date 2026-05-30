// Parksmart Davanagere - Logic
document.addEventListener('DOMContentLoaded', () => {
    // Global State
    let currentZone = 'All';
    let currentVehicle = 'Car';
    let searchQuery = '';
    let selectedSlot = null;

    // --- UTILS ---
    const formatCurrency = (amount) => `Rs. ${amount}`;

    const showToast = (message, type = 'info') => {
        // Simple console fallback or a future toast implementation
        console.log(`[${type}] ${message}`);
        // Optionally alert for critical errors
        if (type === 'error') alert(message);
    };

    const countUp = (elementId, target) => {
        const el = document.getElementById(elementId);
        if (!el) return;
        let count = 0;
        const speed = target / 50;
        const timer = setInterval(() => {
            count += speed;
            if (count >= target) {
                el.innerText = target;
                clearInterval(timer);
            } else {
                el.innerText = Math.floor(count);
            }
        }, 30);
    };

    // --- SEARCH & FILTER ---
    const fetchSlots = async () => {
        const grid = document.getElementById('locationsGrid');
        if (!grid) return;

        // Show loading or empty state if no search/zone
        if (searchQuery === '' && currentZone === 'All') {
            grid.innerHTML = `
                <div class="empty-state">
                    <i class="fas fa-search-location"></i>
                    <h2>Search or select a zone to find parking slots</h2>
                    <p>Enter a locality name or pick a zone from the filters above.</p>
                </div>`;
            return;
        }

        try {
            const res = await fetch('/api/search_slots', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ zone: currentZone, search: searchQuery, vehicle_type: currentVehicle })
            });
            const data = await res.json();
            renderLocations(data);
        } catch (err) {
            console.error('Error fetching slots:', err);
        }
    };

    const renderLocations = (locations) => {
        const grid = document.getElementById('locationsGrid');
        if (locations.length === 0) {
            grid.innerHTML = `<div class="empty-state"><h2>No localities found matching your search.</h2></div>`;
            return;
        }

        grid.innerHTML = locations.map(loc => `
            <div class="location-card glass">
                <div class="location-info">
                    <span class="zone-badge zone-${loc.zone.toLowerCase()}">${loc.zone}</span>
                    <h3>${loc.name}</h3>
                    <p style="color: var(--text-muted); font-size: 0.85rem;"><i class="fas fa-map-marker-alt"></i> ${loc.address}</p>
                </div>
                <div style="display: flex; justify-content: space-between; margin-top: 10px;">
                    <span>Available: <b>${loc.available}</b> / ${loc.total}</span>
                </div>
                <div class="slot-grid">
                    ${loc.slots.map(slot => `
                        <div class="slot-circle ${slot.status === 'available' ? 'slot-available' : 'slot-booked'}" 
                             onclick="${slot.status === 'available' ? `window.openBookingModal(${JSON.stringify(slot).replace(/"/g, '&quot;')}, '${loc.name}')` : ''}">
                            ${slot.number}
                        </div>
                    `).join('')}
                </div>
            </div>
        `).join('');
    };

    // --- BOOKING FLOW ---
    window.openBookingModal = (slot, locationName) => {
        window.selectedSlot = slot; // Make global to persist across modals
        document.getElementById('bookingSlotInfo').innerText = `${locationName} - Slot ${slot.number}`;
        document.getElementById('bookingModal').style.display = 'flex';
        window.updatePriceDisplay();
    };

    window.updatePriceDisplay = () => {
        const hours = document.getElementById('bookingDuration').value;
        const rate = currentVehicle === 'Car' ? 40 : 20;
        const max = currentVehicle === 'Car' ? 350 : 180;
        const total = Math.min(hours * rate, max);
        document.getElementById('durationDisplay').innerText = `${hours} hr(s)`;
        document.getElementById('totalPriceDisplay').innerText = formatCurrency(total);
    };

    window.handleBooking = async () => {
        const vehicleNum = document.getElementById('vehicleNumber').value.trim();
        const duration = document.getElementById('bookingDuration').value;

        // Validation: KA17AB1234
        const vRegex = /^[A-Z]{2}\d{2}[A-Z]{1,2}\d{4}$/;
        if (!vRegex.test(vehicleNum)) {
            alert('Please enter a valid vehicle number (e.g., KA17AB1234)');
            return;
        }

        // Proceed to payment
        document.getElementById('bookingModal').style.display = 'none';
        document.getElementById('paymentModal').style.display = 'flex';
        document.getElementById('payAmount').innerText = document.getElementById('totalPriceDisplay').innerText;
    };

    window.processPayment = async () => {
        const pin = document.getElementById('upiPin').value;
        if (pin.length !== 4) {
            alert('Enter 4-digit PIN');
            return;
        }

        const loader = document.getElementById('paymentLoader');
        const payBody = document.getElementById('paymentBody');
        payBody.style.display = 'none';
        loader.style.display = 'block';

        // Simulate processing
        setTimeout(async () => {
            try {
                const res = await fetch('/api/book_slot', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({
                        slot_id: window.selectedSlot.id,
                        duration_hours: document.getElementById('bookingDuration').value,
                        vehicle_number: document.getElementById('vehicleNumber').value.trim(),
                        upi_pin: pin
                    })
                });
                const data = await res.json();
                if (data.success) {
                    showSuccess(data);
                } else {
                    alert(data.error);
                    location.reload();
                }
            } catch (err) {
                console.error(err);
                alert('Payment failed. Please try again.');
                location.reload();
            }
        }, 2000);
    };

    const showSuccess = (data) => {
        document.getElementById('paymentLoader').style.display = 'none';
        document.getElementById('successScreen').style.display = 'block';
        document.getElementById('confettiCanvas').style.display = 'block';

        // Update with REAL database ID
        document.getElementById('successRef').innerText = `BK-${data.booking_id}`;

        // Sound Effect
        playSuccessBeep();

        // Confetti
        startConfetti();

        // Refresh data after 4 seconds
        setTimeout(() => {
            location.reload();
        }, 4000);
    };

    const playSuccessBeep = () => {
        const audioCtx = new (window.AudioContext || window.webkitAudioContext)();
        const oscillator = audioCtx.createOscillator();
        const gainNode = audioCtx.createGain();
        oscillator.connect(gainNode);
        gainNode.connect(audioCtx.destination);
        oscillator.type = 'sine';
        oscillator.frequency.setValueAtTime(880, audioCtx.currentTime);
        oscillator.frequency.exponentialRampToValueAtTime(440, audioCtx.currentTime + 0.5);
        gainNode.gain.setValueAtTime(0.1, audioCtx.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.01, audioCtx.currentTime + 0.5);
        oscillator.start();
        oscillator.stop(audioCtx.currentTime + 0.5);
    };

    // Confetti Animation
    const startConfetti = () => {
        const canvas = document.getElementById('confettiCanvas');
        const ctx = canvas.getContext('2d');
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;

        let pieces = [];
        const colors = ['#f44336', '#e91e63', '#9c27b0', '#673ab7', '#3f51b5', '#2196f3', '#03a9f4', '#00bcd4', '#009688', '#4caf50', '#8bc34a', '#cddc39', '#ffeb3b', '#ffc107', '#ff9800', '#ff5722', '#795548'];

        for (let i = 0; i < 150; i++) {
            pieces.push({
                x: Math.random() * canvas.width,
                y: Math.random() * canvas.height - canvas.height,
                size: Math.random() * 10 + 5,
                color: colors[Math.floor(Math.random() * colors.length)],
                rotation: Math.random() * 360,
                speed: Math.random() * 3 + 2
            });
        }

        function update() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            pieces.forEach(p => {
                p.y += p.speed;
                p.rotation += p.speed;
                ctx.fillStyle = p.color;
                ctx.save();
                ctx.translate(p.x, p.y);
                ctx.rotate(p.rotation * Math.PI / 180);
                ctx.fillRect(-p.size / 2, -p.size / 2, p.size, p.size);
                ctx.restore();
            });
            requestAnimationFrame(update);
        }
        update();
    };

    // --- USER BOOKINGS ---
    const fetchUserBookings = async () => {
        const tableBody = document.getElementById('bookingsTableBody');
        if (!tableBody) return;
        try {
            const res = await fetch('/api/user/bookings');
            const data = await res.json();
            tableBody.innerHTML = data.map(b => `
                <tr>
                    <td>${b.location}</td>
                    <td>${b.slot_number}</td>
                    <td>${b.vehicle_number}</td>
                    <td>${b.duration_hours}h</td>
                    <td>${formatCurrency(b.amount)}</td>
                    <td><span class="status-badge status-${b.status.toLowerCase()}">${b.status}</span></td>
                    <td>${b.start_time}</td>
                    <td>
                        ${b.status === 'Booked' ? `<button class="btn-primary" style="padding: 5px 10px; font-size: 0.8rem;" onclick="requestCancel(${b.id})">Cancel</button>` : '-'}
                    </td>
                </tr>
            `).join('');
        } catch (err) { console.error(err); }
    };

    window.requestCancel = async (id) => {
        if (!confirm('Are you sure you want to request cancellation? (50% refund only)')) return;
        const res = await fetch('/api/cancel_request', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ booking_id: id })
        });
        const data = await res.json();
        if (data.success) {
            fetchUserBookings();
            showToast('Cancellation request submitted.');
        }
    };

    // --- DASHBOARD SWITCHING ---
    window.switchTab = (tabId) => {
        const section = document.getElementById(tabId + 'Section');
        if (!section) return;

        document.querySelectorAll('.tab-section').forEach(s => s.style.display = 'none');
        section.style.display = 'block';

        document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
        const navItem = document.querySelector(`[onclick="switchTab('${tabId}')"]`);
        if (navItem) navItem.classList.add('active');

        // User Tabs
        if (tabId === 'myBookings') fetchUserBookings();
        if (tabId === 'payments') fetchUserPayments();

        // Admin Tabs
        if (tabId === 'adminDashboard') fetchAdminStats();
        if (tabId === 'adminBookings') fetchAllBookings();
        if (tabId === 'adminUsers') fetchAdminUsers();
        if (tabId === 'adminPayments') fetchAdminPayments();
        if (tabId === 'adminCancellations') fetchCancellationRequests();
    };

    const fetchUserPayments = async () => {
        const tableBody = document.getElementById('paymentsTableBody');
        if (!tableBody) return;
        try {
            const res = await fetch('/api/user/bookings'); // Re-using endpoint for payment details
            const data = await res.json();
            tableBody.innerHTML = data.map(b => `
                <tr>
                    <td>${b.start_time}</td>
                    <td>BK-${b.id}</td>
                    <td>${formatCurrency(b.amount)}</td>
                    <td>${b.upi_ref}</td>
                    <td><span class="status-badge status-${b.status.toLowerCase()}">${b.status}</span></td>
                </tr>
            `).join('');
        } catch (err) { console.error(err); }
    };

    // --- SEARCH DEBOUNCE ---
    let debounceTimer;
    const handleSearch = (e) => {
        searchQuery = e.target.value;
        clearTimeout(debounceTimer);
        debounceTimer = setTimeout(fetchSlots, 300);
    };

    // --- ADMIN LOGIC ---
    const fetchAdminStats = async () => {
        if (!document.getElementById('adminOccupancy')) return;
        const res = await fetch('/api/admin/stats');
        const data = await res.json();
        countUp('adminOccupancy', data.occupancy_rate);
        countUp('adminEarnings', data.today_earnings);
        countUp('adminActive', data.active_bookings);
        countUp('adminAvailable', data.available_slots);

        initChart();
        renderZoneStats();
    };

    const initChart = async () => {
        const ctx = document.getElementById('weeklyChart');
        if (!ctx) return;
        const res = await fetch('/api/admin/weekly_bookings');
        const data = await res.json();

        const labels = Object.keys(data);
        const datasets = ['North', 'South', 'East', 'West'].map((zone, i) => ({
            label: zone,
            data: labels.map(l => data[l][zone]),
            backgroundColor: ['#3b82f6', '#22c55e', '#f59e0b', '#ef4444'][i],
            borderRadius: 5
        }));

        new Chart(ctx, {
            type: 'bar',
            data: { labels, datasets },
            options: {
                responsive: true,
                plugins: { legend: { labels: { color: '#fff' } } },
                scales: {
                    x: { ticks: { color: '#fff' }, grid: { display: false } },
                    y: { ticks: { color: '#fff' }, grid: { color: 'rgba(255,255,255,0.1)' } }
                }
            }
        });
    };

    const renderZoneStats = async () => {
        const container = document.getElementById('zoneStatsGrid');
        if (!container) return;
        const res = await fetch('/api/admin/zone_stats');
        const data = await res.json();
        container.innerHTML = data.map(z => `
            <div class="stat-card glass">
                <h4>${z.zone} Zone</h4>
                <div style="margin: 15px 0;">
                    <div style="display: flex; justify-content: space-between; font-size: 0.8rem; margin-bottom: 5px;">
                        <span>Occupancy</span>
                        <span>${z.occupancy}%</span>
                    </div>
                    <div style="background: rgba(255,255,255,0.1); height: 8px; border-radius: 4px;">
                        <div style="background: var(--primary); width: ${z.occupancy}%; height: 100%; border-radius: 4px; transition: width 1s;"></div>
                    </div>
                </div>
                <div style="font-size: 0.85rem; color: var(--text-muted);">
                    Avail: ${z.available} | Booked: ${z.booked}
                </div>
            </div>
        `).join('');
    };

    window.fetchAllBookings = async () => {
        const tableBody = document.getElementById('adminBookingsTableBody');
        if (!tableBody) return;
        const res = await fetch('/api/admin/all_bookings');
        const data = await res.json();
        tableBody.innerHTML = data.map(b => `
            <tr>
                <td>#${b.id}</td>
                <td>${b.username}</td>
                <td>${b.location}</td>
                <td>${b.slot_number}</td>
                <td>${b.vehicle_number}</td>
                <td>${b.duration_hours}h</td>
                <td>Rs. ${b.amount}</td>
                <td><span class="status-badge status-${b.status.toLowerCase()}">${b.status}</span></td>
                <td>${b.start_time}</td>
            </tr>
        `).join('');
    };

    window.fetchAdminUsers = async () => {
        const tableBody = document.getElementById('adminUsersTableBody');
        if (!tableBody) return;
        const res = await fetch('/api/admin/users');
        const data = await res.json();
        tableBody.innerHTML = data.map(u => `
            <tr>
                <td>
                    <b>${u.username}</b><br>
                    <small>${u.email}</small><br>
                    <small>${u.phone}</small>
                </td>
                <td>${u.joined}</td>
                <td>${u.total_bookings}</td>
                <td>Rs. ${u.total_paid}</td>
                <td><small>${u.vehicles.join(', ')}</small></td>
            </tr>
        `).join('');
    };

    window.fetchAdminPayments = async () => {
        const tableBody = document.getElementById('adminPaymentsTableBody');
        if (!tableBody) return;
        const res = await fetch('/api/admin/all_payments');
        const data = await res.json();
        tableBody.innerHTML = data.map(p => `
            <tr>
                <td>BK-${p.booking_id}</td>
                <td>${p.payment_time}</td>
                <td>${p.username}</td>
                <td>Rs. ${p.amount}</td>
                <td>${p.upi_ref}</td>
                <td><span class="status-badge status-${p.status.toLowerCase()}">${p.status}</span></td>
            </tr>
        `).join('');
    };

    window.handleAdminCancellation = async (id, action) => {
        const res = await fetch('/api/admin/handle_cancellation', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ booking_id: id, action })
        });
        const data = await res.json();
        if (data.success) {
            fetchCancellationRequests();
        }
    };

    const fetchCancellationRequests = async () => {
        const table = document.getElementById('cancellationTableBody');
        if (!table) return;
        const res = await fetch('/api/admin/cancellation_requests');
        const data = await res.json();
        if (data.length === 0) {
            table.innerHTML = `<tr><td colspan="6" style="text-align:center; padding: 20px; color: var(--text-muted);">No pending cancellation requests</td></tr>`;
            return;
        }
        table.innerHTML = data.map(r => `
            <tr>
                <td>${r.username}<br><small>${r.phone}</small></td>
                <td>${r.location}<br><small>Slot: ${r.slot_number}</small></td>
                <td>${r.vehicle_number}</td>
                <td>${formatCurrency(r.amount)}</td>
                <td><b>${formatCurrency(r.refund_amount)}</b></td>
                <td>
                    <button class="btn-primary" style="background: var(--success); padding: 5px 10px; width: auto;" onclick="handleAdminCancellation(${r.id}, 'accept')">Accept</button>
                    <button class="btn-primary" style="background: var(--danger); padding: 5px 10px; width: auto; margin-top: 5px;" onclick="handleAdminCancellation(${r.id}, 'deny')">Deny</button>
                </td>
            </tr>
        `).join('');
    };

    // --- INITIALIZATION ---
    const welcomeH1 = document.querySelector('.welcome-msg h1');
    if (welcomeH1) {
        const text = welcomeH1.innerText;
        welcomeH1.innerText = '';
        let i = 0;
        const typeEffect = setInterval(() => {
            if (i < text.length) {
                welcomeH1.innerText += text.charAt(i);
                i++;
            } else {
                clearInterval(typeEffect);
            }
        }, 50);
    }
    const searchEl = document.getElementById('localitySearch');
    if (searchEl) searchEl.addEventListener('input', handleSearch);

    window.setZone = (zone) => {
        currentZone = zone;
        document.querySelectorAll('.filter-chip').forEach(c => c.classList.remove('active'));
        document.querySelector(`[onclick="setZone('${zone}')"]`).classList.add('active');
        fetchSlots();
    };

    window.toggleVehicle = (type) => {
        currentVehicle = type;
        document.querySelectorAll('.vehicle-btn').forEach(b => b.classList.remove('active'));
        document.querySelector(`[onclick="toggleVehicle('${type}')"]`).classList.add('active');
        fetchSlots();
    };

    window.closeModal = (id) => {
        document.getElementById(id).style.display = 'none';
    };

    // Run Initial Data Fetches
    if (document.getElementById('locationsGrid')) {
        fetchSlots();
        fetch('/api/user/stats').then(r => r.json()).then(data => {
            countUp('statTotalLocs', data.total_locations);
            countUp('statAvailSlots', data.available_slots);
            countUp('statBookedSlots', data.booked_slots);
            countUp('statMyBookings', data.my_active);
        });
    }

    if (document.getElementById('adminOccupancy')) {
        fetchAdminStats();
        fetchCancellationRequests();
    }
});
