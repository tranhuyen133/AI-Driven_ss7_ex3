export const MIN_MINUTES = 15;
export const DEFAULT_MAX_MINUTES = 120;
export const ROOM_MAX_MINUTES = {'Phòng Mai': 240};

const toMinutes = (time) => {
  const [hours, minutes] = time.split(':').map(Number);
  return hours * 60 + minutes;
};

export const maxMinutesFor = (roomName) => ROOM_MAX_MINUTES[roomName] ?? DEFAULT_MAX_MINUTES;

export function checkDuration(startTime, endTime, roomName) {
  const length = toMinutes(endTime) - toMinutes(startTime);
  if (length < MIN_MINUTES) return `Mỗi lịch cần dài ít nhất ${MIN_MINUTES} phút`;
  const maxMinutes = maxMinutesFor(roomName);
  if (length > maxMinutes) {
    return `${roomName || 'Phòng này'} chỉ cho đặt tối đa ${maxMinutes / 60} giờ mỗi lịch`;
  }
  return null;
}
