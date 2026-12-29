export interface Hotel {
  id: number;
  name: string;
  image: string;
  level: string;
  rating: number;
  reviews: number;
  location: string;
  distance: string;
  price: number;
  tags: string[];
  description: string;
  rooms: Room[];
}

export interface Room {
  id: number;
  name: string;
  image: string;
  bedType: string;
  size: string;
  breakfast: string;
  price: number;
  available: number;
}

export interface OrderItem {
  id: string;
  hotelName: string;
  roomName: string;
  checkInDate: string;
  checkOutDate: string;
  price: number;
  status: string;
}

export interface MenuItem {
  icon: string;
  name: string;
}

// 全等级酒店数据，每个酒店均配置房型
export const mockHotels: Hotel[] = [
  {
    id: 1,
    name: "城市快捷酒店",
    image: "https://picsum.photos/400/200?random=1",
    level: "经济型",
    rating: 4.2,
    reviews: 856,
    location: "火车站旁",
    distance: "距您2公里",
    price: 199,
    tags: ["免费停车", "24小时前台"],
    description: "高性价比经济型酒店，地理位置优越，出行便利。",
    rooms: [
      { id: 101, name: "标准大床房", image: "https://picsum.photos/200/150?random=11", bedType: "1.5米大床", size: "20㎡", breakfast: "不含早", price: 199, available: 8 },
      { id: 102, name: "标准双床房", image: "https://picsum.photos/200/150?random=12", bedType: "1.2米双床", size: "22㎡", breakfast: "不含早", price: 219, available: 6 }
    ]
  },
  {
    id: 2,
    name: "城市中心精品酒店",
    image: "https://picsum.photos/400/200?random=2",
    level: "舒适型",
    rating: 4.8,
    reviews: 1256,
    location: "市中心商业区",
    distance: "距您0.5公里",
    price: 399,
    tags: ["免费早餐", "免费停车", "健身房"],
    description: "位于城市核心商圈，交通便利，配套设施完善。",
    rooms: [
      { id: 201, name: "标准大床房", image: "https://picsum.photos/200/150?random=21", bedType: "1.8米大床", size: "25㎡", breakfast: "含双早", price: 399, available: 5 },
      { id: 202, name: "豪华双床房", image: "https://picsum.photos/200/150?random=22", bedType: "1.2米双床", size: "30㎡", breakfast: "含双早", price: 499, available: 3 }
    ]
  },
  {
    id: 3,
    name: "云端行政酒店",
    image: "https://picsum.photos/400/200?random=3",
    level: "高档型",
    rating: 4.7,
    reviews: 1560,
    location: "CBD商务区",
    distance: "距您2公里",
    price: 599,
    tags: ["行政酒廊", "会议室", "免费洗衣"],
    description: "面向商务客群，配备专业会议设施与行政服务。",
    rooms: [
      { id: 301, name: "行政大床房", image: "https://picsum.photos/200/150?random=31", bedType: "1.8米大床", size: "32㎡", breakfast: "含双早", price: 599, available: 4 },
      { id: 302, name: "商务套房", image: "https://picsum.photos/200/150?random=32", bedType: "2.0米大床", size: "45㎡", breakfast: "含双早", price: 899, available: 2 }
    ]
  },
  {
    id: 4,
    name: "海景度假酒店",
    image: "https://picsum.photos/400/200?random=4",
    level: "豪华型",
    rating: 4.9,
    reviews: 2341,
    location: "海滨度假区",
    distance: "距您15公里",
    price: 899,
    tags: ["私人海滩", "无边泳池", "海景套房"],
    description: "一线海景豪华度假酒店，独享私人海滩与星级服务。",
    rooms: [
      { id: 401, name: "海景大床房", image: "https://picsum.photos/200/150?random=41", bedType: "2.0米大床", size: "35㎡", breakfast: "含双早", price: 899, available: 2 },
      { id: 402, name: "豪华海景套房", image: "https://picsum.photos/200/150?random=42", bedType: "2.2米大床", size: "55㎡", breakfast: "含双早", price: 1599, available: 1 }
    ]
  }
];

// 模拟订单数据
export const mockOrders: OrderItem[] = [
  {
    id: "ORD20250612001",
    hotelName: "城市中心精品酒店",
    roomName: "标准大床房",
    checkInDate: "2025-06-12",
    checkOutDate: "2025-06-14",
    price: 798,
    status: "待支付"
  },
  {
    id: "ORD20250610002",
    hotelName: "海景度假酒店",
    roomName: "海景大床房",
    checkInDate: "2025-06-10",
    checkOutDate: "2025-06-12",
    price: 1798,
    status: "已完成"
  }
];