import { ShoppingCart, Mail, Phone, MapPin, Facebook, Twitter, Linkedin } from 'lucide-react';

export default function Footer() {
  return (
    <footer className="bg-gray-900 text-gray-300">
      <div className="container mx-auto px-4 py-12">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-8">
          <div>
            <div className="flex items-center space-x-2 mb-4">
              <ShoppingCart className="w-8 h-8 text-blue-500" />
              <span className="text-2xl font-bold text-white">TemplateVN</span>
            </div>
            <p className="text-sm leading-relaxed">
              Cung cấp các giải pháp website, landing page, mini app chuyên nghiệp với giá cả hợp lý, phù hợp với mọi doanh nghiệp Việt Nam.
            </p>
            <div className="flex space-x-4 mt-6">
              <a href="#" className="hover:text-blue-500 transition-colors">
                <Facebook className="w-5 h-5" />
              </a>
              <a href="#" className="hover:text-blue-500 transition-colors">
                <Twitter className="w-5 h-5" />
              </a>
              <a href="#" className="hover:text-blue-500 transition-colors">
                <Linkedin className="w-5 h-5" />
              </a>
            </div>
          </div>

          <div>
            <h3 className="text-white font-bold text-lg mb-4">Sản phẩm</h3>
            <ul className="space-y-2 text-sm">
              <li><a href="#" className="hover:text-blue-500 transition-colors">Landing Page</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Zalo Mini App</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Website Bán Hàng</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Website Quản Lý</a></li>
            </ul>
          </div>

          <div>
            <h3 className="text-white font-bold text-lg mb-4">Hỗ trợ</h3>
            <ul className="space-y-2 text-sm">
              <li><a href="#" className="hover:text-blue-500 transition-colors">Hướng dẫn sử dụng</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Chính sách bảo mật</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Điều khoản sử dụng</a></li>
              <li><a href="#" className="hover:text-blue-500 transition-colors">Câu hỏi thường gặp</a></li>
            </ul>
          </div>

          <div>
            <h3 className="text-white font-bold text-lg mb-4">Liên hệ</h3>
            <ul className="space-y-3 text-sm">
              <li className="flex items-start space-x-2">
                <MapPin className="w-5 h-5 mt-0.5 flex-shrink-0" />
                <span>123 Đường ABC, Quận 1, TP. Hồ Chí Minh</span>
              </li>
              <li className="flex items-center space-x-2">
                <Phone className="w-5 h-5 flex-shrink-0" />
                <span>0901 234 567</span>
              </li>
              <li className="flex items-center space-x-2">
                <Mail className="w-5 h-5 flex-shrink-0" />
                <span>contact@templatevn.com</span>
              </li>
            </ul>
          </div>
        </div>

        <div className="border-t border-gray-800 mt-8 pt-8 text-center text-sm">
          <p>&copy; 2024 TemplateVN. Bản quyền thuộc về chúng tôi.</p>
        </div>
      </div>
    </footer>
  );
}
