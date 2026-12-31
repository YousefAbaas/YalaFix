export enum TechCategory {
  ac = 'ac',
  plumbing = 'plumbing',
  electrical = 'electrical',
  electronics = 'electronics',
}

export interface ServiceItem {
  title: string;
  priceSar: number;
  note?: string;
}

export interface ReviewItem {
  author: string;
  rating: number;
  text: string;
}

export interface Technician {
  id: string;
  name: string;
  specialty: string;
  bio: string;
  category: TechCategory;
  rating: number;
  km: number;
  reviews: number;
  years: number;
  etaMinutes: number;
  availableNow: boolean;
  tags: string[];
  services: ServiceItem[];
  reviewList: ReviewItem[];
}

export interface Conversation {
  tech: Technician;
  last: string;
  time: string;
  unread: boolean;
}

export enum Severity {
  simple = 'simple',
  complex = 'complex',
  danger = 'danger',
}

export interface Diagnosis {
  severity: Severity;
  heading: string;
  steps: string[];
  note: string;
}

export interface HistoryItem {
  title: string;
  time: string;
}

export interface HistoryGroup {
  title: string;
  items: HistoryItem[];
}

export enum OrderStatus {
  inProgress = 'inProgress',
  done = 'done',
  awaitingApproval = 'awaitingApproval',
  cancelled = 'cancelled',
  diagnosing = 'diagnosing',
  dispute = 'dispute',
}

export enum OrderFilter {
  all = 'all',
  inProgress = 'inProgress',
  awaiting = 'awaiting',
  done = 'done',
  cancelled = 'cancelled',
}

export function orderFilterMatches(filter: OrderFilter, status: OrderStatus): boolean {
  switch (filter) {
    case OrderFilter.all:
      return true;
    case OrderFilter.inProgress:
      return status === OrderStatus.inProgress || status === OrderStatus.diagnosing;
    case OrderFilter.awaiting:
      return status === OrderStatus.awaitingApproval;
    case OrderFilter.done:
      return status === OrderStatus.done;
    case OrderFilter.cancelled:
      return status === OrderStatus.cancelled;
  }
}

export interface OrderSummary {
  number: string;
  device: string;
  date: Date;
  status: OrderStatus;
}
