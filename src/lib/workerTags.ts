export interface WorkerTag {
  id: string;
  tagNumber: string;
  createdAt: string;
  available: boolean;
}

export const workerTagNumberPattern = /^[0-9]{7}$/;

export function normalizeWorkerTagNumber(value: string) {
  return value.replace(/\s+/g, '');
}
