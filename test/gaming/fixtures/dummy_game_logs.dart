/// Sample responses for GET /api/log-2 and /api/log-3.
Map<String, dynamic> dummyGameLogResponse({
  required bool is2D,
  required bool isWeekly,
}) => {
  'code': 200,
  'message': 'Dummy bet logs',
  'data': is2D ? (isWeekly ? _weekly2D : _daily2D) : _daily3D,
};

const _daily2D = {
  '2026-11-27': {
    'morning': [_twoDMorningWithCommission],
    'morning_bet_amount': 3000,
    'morning_commession': 300,
    'morning_charge': 2700,
    'morning_win': 1000,
    'evening': [_twoDEveningWithCommission],
    'evening_bet_amount': 1500,
    'evening_commession': 150,
    'evening_charge': 1350,
    'evening_win': 0,
  },
  '2026-11-26': {
    'morning': [_twoDMorningWithoutCommission],
    'morning_bet_amount': 2000,
    'morning_commession': 0,
    'morning_charge': 2000,
    'morning_win': 0,
    'evening': [],
  },
};

const _weekly2D = {
  '2026-11-23 ~ 2026-11-27': {
    'morning': [_twoDMorningWithCommission, _twoDMorningWithoutCommission],
    'morning_bet_amount': 5000,
    'morning_commession': 300,
    'morning_charge': 4700,
    'morning_win': 1000,
    'evening': [_twoDEveningWithCommission],
    'evening_bet_amount': 1500,
    'evening_commession': 150,
    'evening_charge': 1350,
    'evening_win': 0,
  },
};

const _twoDMorningWithCommission = {
  'date': '2026-11-27T10:15:00+06:30',
  'status': 'Morning',
  'total_bet_amount': 3000,
  'commession': 300,
  'total_amount': 2700,
  'p': 1,
  'r': 0,
  'bet': [
    {'number': '15', 'amount': 1000, 'p': 1, 'r': 0},
    {'number': '09', 'amount': 2000, 'p': 0, 'r': 0},
  ],
};

const _twoDEveningWithCommission = {
  'date': '2026-11-27T15:05:00+06:30',
  'status': 'Evening',
  'total_bet_amount': 1500,
  'commession': 150,
  'total_amount': 1350,
  'p': 0,
  'r': 0,
  'bet': [
    {'number': '67', 'amount': 1500, 'p': 0, 'r': 0},
  ],
};

const _twoDMorningWithoutCommission = {
  'date': '2026-11-26T10:05:00+06:30',
  'status': 'Morning',
  'total_bet_amount': 2000,
  'commession': 0,
  'total_amount': 2000,
  'p': 0,
  'r': 0,
  'bet': [
    {'number': '23', 'amount': 1200, 'p': 0, 'r': 0},
    {'number': '32', 'amount': 800, 'p': 0, 'r': 0},
  ],
};

const _daily3D = {
  '2026-11-16': {
    'morning': [
      {
        'date': '2026-11-16T12:10:00+06:30',
        'status': 'Morning',
        'total_bet_amount': 1500,
        'commession': 225,
        'total_amount': 1275,
        'p': 1,
        'r': 0,
        'bet': [
          {'number': '064', 'amount': 1000, 'p': 1, 'r': 0},
          {'number': '123', 'amount': 500, 'p': 0, 'r': 0},
        ],
      },
      {
        'date': '2026-11-15T12:10:00+06:30',
        'status': 'Morning',
        'total_bet_amount': 1000,
        'commession': 0,
        'total_amount': 1000,
        'p': 0,
        'r': 1,
        'bet': [
          {'number': '406', 'amount': 600, 'p': 0, 'r': 1},
          {'number': '210', 'amount': 400, 'p': 0, 'r': 0},
        ],
      },
    ],
    'morning_bet_amount': 2500,
    'morning_commession': 225,
    'morning_charge': 2275,
    'morning_win': 1000,
    'morning_win_r': 600,
    'evening': [],
  },
};
