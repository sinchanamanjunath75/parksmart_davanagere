BEGIN TRANSACTION;
CREATE TABLE bookings (
	id INTEGER NOT NULL, 
	user_id INTEGER NOT NULL, 
	slot_id INTEGER NOT NULL, 
	vehicle_number VARCHAR(20) NOT NULL, 
	start_time DATETIME, 
	duration_hours INTEGER NOT NULL, 
	end_time DATETIME NOT NULL, 
	status VARCHAR(20), 
	total_amount FLOAT NOT NULL, 
	created_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(user_id) REFERENCES users (id), 
	FOREIGN KEY(slot_id) REFERENCES slots (id)
);
INSERT INTO "bookings" VALUES(1,2,21,'KA17AB1234','2026-05-04 15:23:45.560432',6,'2026-05-04 21:23:45.560432','Refunded',240.0,'2026-05-04 15:23:45.567781');
INSERT INTO "bookings" VALUES(2,2,76,'KA17AB4234','2026-05-04 15:26:11.518810',3,'2026-05-04 18:26:11.518810','Booked',60.0,'2026-05-04 15:26:11.520430');
INSERT INTO "bookings" VALUES(3,2,217,'KA17AB1299','2026-05-04 15:26:48.460005',23,'2026-05-05 14:26:48.460005','Booked',350.0,'2026-05-04 15:26:48.462221');
INSERT INTO "bookings" VALUES(4,2,280,'KA17NB1234','2026-05-04 15:27:42.989141',5,'2026-05-04 20:27:42.989141','Denied',100.0,'2026-05-04 15:27:42.990536');
INSERT INTO "bookings" VALUES(5,2,41,'KA17AB4234','2026-05-04 15:31:31.589137',8,'2026-05-04 23:31:31.589137','Booked',320.0,'2026-05-04 15:31:31.590897');
CREATE TABLE locations (
	id INTEGER NOT NULL, 
	name VARCHAR(100) NOT NULL, 
	zone VARCHAR(20) NOT NULL, 
	address VARCHAR(200) NOT NULL, 
	total_slots INTEGER, 
	PRIMARY KEY (id)
);
INSERT INTO "locations" VALUES(1,'Jalinagar','North','Jalinagar Main Road, Davanagere',10);
INSERT INTO "locations" VALUES(2,'MCC B Block','North','MCC B Block, Davanagere',10);
INSERT INTO "locations" VALUES(3,'Nittuvalli','North','Nittuvalli Cross, Davanagere',10);
INSERT INTO "locations" VALUES(4,'Hadadi Road','North','Hadadi Road, Davanagere',10);
INSERT INTO "locations" VALUES(5,'Anagodu','North','Anagodu, Davanagere',10);
INSERT INTO "locations" VALUES(6,'Kelageri','North','Kelageri, Davanagere',10);
INSERT INTO "locations" VALUES(7,'Avaragere','North','Avaragere, Davanagere',10);
INSERT INTO "locations" VALUES(8,'PJ Extension','South','PJ Extension, Davanagere',10);
INSERT INTO "locations" VALUES(9,'Kondajji','South','Kondajji, Davanagere',10);
INSERT INTO "locations" VALUES(10,'Bathi','South','Bathi, Davanagere',10);
INSERT INTO "locations" VALUES(11,'Harihara Road','South','Harihara Road, Davanagere',10);
INSERT INTO "locations" VALUES(12,'Lokikere Road','South','Lokikere Road, Davanagere',10);
INSERT INTO "locations" VALUES(13,'Saraswathipuram','South','Saraswathipuram, Davanagere',10);
INSERT INTO "locations" VALUES(14,'Vidyanagar','South','Vidyanagar, Davanagere',10);
INSERT INTO "locations" VALUES(15,'Vinobanagar','South','Vinobanagar, Davanagere',10);
INSERT INTO "locations" VALUES(16,'P J Extension 2','East','P J Extension 2nd Stage, Davanagere',10);
INSERT INTO "locations" VALUES(17,'Beside Bapuji Hospital','East','Near Bapuji Hospital, Davanagere',10);
INSERT INTO "locations" VALUES(18,'Karur','East','Karur, Davanagere',10);
INSERT INTO "locations" VALUES(19,'Mallandur','East','Mallandur, Davanagere',10);
INSERT INTO "locations" VALUES(20,'Doddabathi','East','Doddabathi, Davanagere',10);
INSERT INTO "locations" VALUES(21,'Shamnur Road','East','Shamnur Road, Davanagere',10);
INSERT INTO "locations" VALUES(22,'Vinoba Nagar Layout','East','Vinoba Nagar Layout, Davanagere',10);
INSERT INTO "locations" VALUES(23,'Bhavani Nagar','East','Bhavani Nagar, Davanagere',10);
INSERT INTO "locations" VALUES(24,'Magadi Road','West','Magadi Road, Davanagere',10);
INSERT INTO "locations" VALUES(25,'K R Road','West','K R Road, Davanagere',10);
INSERT INTO "locations" VALUES(26,'Bus Stand Area','West','Near KSRTC Bus Stand, Davanagere',10);
INSERT INTO "locations" VALUES(27,'City Market','West','City Market, Davanagere',10);
INSERT INTO "locations" VALUES(28,'Mandipet','West','Mandipet, Davanagere',10);
INSERT INTO "locations" VALUES(29,'Arilkatte','West','Arilkatte, Davanagere',10);
INSERT INTO "locations" VALUES(30,'Taralabalu Badavane','West','Taralabalu Badavane, Davanagere',10);
CREATE TABLE payments (
	id INTEGER NOT NULL, 
	booking_id INTEGER NOT NULL, 
	user_id INTEGER NOT NULL, 
	amount FLOAT NOT NULL, 
	payment_time DATETIME, 
	upi_ref VARCHAR(30) NOT NULL, 
	status VARCHAR(20), 
	PRIMARY KEY (id), 
	FOREIGN KEY(booking_id) REFERENCES bookings (id), 
	FOREIGN KEY(user_id) REFERENCES users (id)
);
INSERT INTO "payments" VALUES(1,1,2,120.0,'2026-05-04 15:23:45.585870','UPI5894984576','Refunded');
INSERT INTO "payments" VALUES(2,2,2,60.0,'2026-05-04 15:26:11.532479','UPI7315229885','Paid');
INSERT INTO "payments" VALUES(3,3,2,350.0,'2026-05-04 15:26:48.479744','UPI3651622326','Paid');
INSERT INTO "payments" VALUES(4,4,2,100.0,'2026-05-04 15:27:43.013060','UPI5771687719','Paid');
INSERT INTO "payments" VALUES(5,5,2,320.0,'2026-05-04 15:31:31.603206','UPI0365956616','Paid');
CREATE TABLE slots (
	id INTEGER NOT NULL, 
	location_id INTEGER NOT NULL, 
	slot_number VARCHAR(10) NOT NULL, 
	vehicle_type VARCHAR(10) NOT NULL, 
	status VARCHAR(20), 
	current_booking_id INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(location_id) REFERENCES locations (id)
);
INSERT INTO "slots" VALUES(1,1,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(2,1,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(3,1,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(4,1,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(5,1,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(6,1,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(7,1,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(8,1,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(9,1,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(10,1,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(11,2,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(12,2,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(13,2,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(14,2,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(15,2,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(16,2,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(17,2,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(18,2,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(19,2,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(20,2,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(21,3,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(22,3,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(23,3,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(24,3,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(25,3,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(26,3,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(27,3,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(28,3,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(29,3,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(30,3,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(31,4,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(32,4,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(33,4,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(34,4,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(35,4,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(36,4,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(37,4,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(38,4,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(39,4,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(40,4,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(41,5,'C1','Car','booked',5);
INSERT INTO "slots" VALUES(42,5,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(43,5,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(44,5,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(45,5,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(46,5,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(47,5,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(48,5,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(49,5,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(50,5,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(51,6,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(52,6,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(53,6,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(54,6,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(55,6,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(56,6,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(57,6,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(58,6,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(59,6,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(60,6,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(61,7,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(62,7,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(63,7,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(64,7,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(65,7,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(66,7,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(67,7,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(68,7,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(69,7,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(70,7,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(71,8,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(72,8,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(73,8,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(74,8,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(75,8,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(76,8,'B3','Bike','booked',2);
INSERT INTO "slots" VALUES(77,8,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(78,8,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(79,8,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(80,8,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(81,9,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(82,9,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(83,9,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(84,9,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(85,9,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(86,9,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(87,9,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(88,9,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(89,9,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(90,9,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(91,10,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(92,10,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(93,10,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(94,10,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(95,10,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(96,10,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(97,10,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(98,10,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(99,10,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(100,10,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(101,11,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(102,11,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(103,11,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(104,11,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(105,11,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(106,11,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(107,11,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(108,11,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(109,11,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(110,11,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(111,12,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(112,12,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(113,12,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(114,12,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(115,12,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(116,12,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(117,12,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(118,12,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(119,12,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(120,12,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(121,13,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(122,13,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(123,13,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(124,13,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(125,13,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(126,13,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(127,13,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(128,13,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(129,13,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(130,13,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(131,14,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(132,14,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(133,14,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(134,14,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(135,14,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(136,14,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(137,14,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(138,14,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(139,14,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(140,14,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(141,15,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(142,15,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(143,15,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(144,15,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(145,15,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(146,15,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(147,15,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(148,15,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(149,15,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(150,15,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(151,16,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(152,16,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(153,16,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(154,16,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(155,16,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(156,16,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(157,16,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(158,16,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(159,16,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(160,16,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(161,17,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(162,17,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(163,17,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(164,17,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(165,17,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(166,17,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(167,17,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(168,17,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(169,17,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(170,17,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(171,18,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(172,18,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(173,18,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(174,18,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(175,18,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(176,18,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(177,18,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(178,18,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(179,18,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(180,18,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(181,19,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(182,19,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(183,19,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(184,19,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(185,19,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(186,19,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(187,19,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(188,19,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(189,19,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(190,19,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(191,20,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(192,20,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(193,20,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(194,20,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(195,20,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(196,20,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(197,20,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(198,20,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(199,20,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(200,20,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(201,21,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(202,21,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(203,21,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(204,21,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(205,21,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(206,21,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(207,21,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(208,21,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(209,21,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(210,21,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(211,22,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(212,22,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(213,22,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(214,22,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(215,22,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(216,22,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(217,22,'C4','Car','booked',3);
INSERT INTO "slots" VALUES(218,22,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(219,22,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(220,22,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(221,23,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(222,23,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(223,23,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(224,23,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(225,23,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(226,23,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(227,23,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(228,23,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(229,23,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(230,23,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(231,24,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(232,24,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(233,24,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(234,24,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(235,24,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(236,24,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(237,24,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(238,24,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(239,24,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(240,24,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(241,25,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(242,25,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(243,25,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(244,25,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(245,25,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(246,25,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(247,25,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(248,25,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(249,25,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(250,25,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(251,26,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(252,26,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(253,26,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(254,26,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(255,26,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(256,26,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(257,26,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(258,26,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(259,26,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(260,26,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(261,27,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(262,27,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(263,27,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(264,27,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(265,27,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(266,27,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(267,27,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(268,27,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(269,27,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(270,27,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(271,28,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(272,28,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(273,28,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(274,28,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(275,28,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(276,28,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(277,28,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(278,28,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(279,28,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(280,28,'B5','Bike','booked',4);
INSERT INTO "slots" VALUES(281,29,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(282,29,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(283,29,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(284,29,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(285,29,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(286,29,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(287,29,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(288,29,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(289,29,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(290,29,'B5','Bike','available',NULL);
INSERT INTO "slots" VALUES(291,30,'C1','Car','available',NULL);
INSERT INTO "slots" VALUES(292,30,'B1','Bike','available',NULL);
INSERT INTO "slots" VALUES(293,30,'C2','Car','available',NULL);
INSERT INTO "slots" VALUES(294,30,'B2','Bike','available',NULL);
INSERT INTO "slots" VALUES(295,30,'C3','Car','available',NULL);
INSERT INTO "slots" VALUES(296,30,'B3','Bike','available',NULL);
INSERT INTO "slots" VALUES(297,30,'C4','Car','available',NULL);
INSERT INTO "slots" VALUES(298,30,'B4','Bike','available',NULL);
INSERT INTO "slots" VALUES(299,30,'C5','Car','available',NULL);
INSERT INTO "slots" VALUES(300,30,'B5','Bike','available',NULL);
CREATE TABLE users (
	id INTEGER NOT NULL, 
	username VARCHAR(80) NOT NULL, 
	email VARCHAR(120) NOT NULL, 
	phone VARCHAR(15) NOT NULL, 
	password_hash VARCHAR(256) NOT NULL, 
	is_admin BOOLEAN, 
	created_at DATETIME, 
	PRIMARY KEY (id), 
	UNIQUE (username), 
	UNIQUE (email)
);
INSERT INTO "users" VALUES(1,'admin','admin@parksmart.com','9999999999','scrypt:32768:8:1$mm9le84eyVutdn25$147b828d070608fb43fe33cc0532969ce07590a246e0f8872d7ff2aef4957a971b81b5271ea26d93547b2f3e624c7bb5fa690234c2cc6d6f6d90698573fa5349',1,'2026-05-04 15:16:51.432725');
INSERT INTO "users" VALUES(2,'Sinchana M','sinchanamanjunath75@gmail.com','8073725569','scrypt:32768:8:1$nBYLSEaEzDpYUEXy$208e639e47995ef73aaacbbcc1e2358685fdedbdee5a9c36eb65279bdb775326ca08a8e3cac8d23b765ba8c88c03388fcc465c122319bd17d815c33d88c4bf8b',0,'2026-05-04 15:18:48.684861');
COMMIT;