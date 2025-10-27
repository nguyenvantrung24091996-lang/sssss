import { ShoppingCart, Menu, X } from 'lucide-react';
import { useState } from 'react';
import { useCart } from '../contexts/CartContext';

interface HeaderProps {
  onNavigate?: () => void;
}

export default function Header({ onNavigate }: HeaderProps) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { cartCount, setIsOpen } = useCart();

  const handleNavClick = (e: React.MouseEvent<HTMLAnchorElement>, href: string) => {
    if (onNavigate) {
      e.preventDefault();
      onNavigate();
      setTimeout(() => {
        if (href === '#') {
          window.scrollTo({ top: 0, behavior: 'smooth' });
        } else {
          const element = document.querySelector(href);
          if (element) {
            element.scrollIntoView({ behavior: 'smooth' });
          }
        }
      }, 100);
    }
  };

  return (
    <header className="fixed top-0 left-0 right-0 bg-white shadow-md z-50">
      <nav className="container mx-auto px-4 py-4">
        <div className="flex items-center justify-between">
          <a
            href="#"
            onClick={(e) => handleNavClick(e, '#')}
            className="flex items-center space-x-2 cursor-pointer"
          >
            <ShoppingCart className="w-8 h-8 text-blue-600" />
            <span className="text-2xl font-bold text-gray-800">TemplateVN</span>
          </a>

          <div className="hidden md:flex items-center space-x-8">
            <a
              href="#"
              onClick={(e) => handleNavClick(e, '#')}
              className="text-gray-700 hover:text-blue-600 font-medium transition-colors cursor-pointer"
            >
              Trang chủ
            </a>
            <a
              href="#products"
              onClick={(e) => handleNavClick(e, '#products')}
              className="text-gray-700 hover:text-blue-600 font-medium transition-colors cursor-pointer"
            >
              Sản phẩm
            </a>
            <a
              href="#blog"
              onClick={(e) => handleNavClick(e, '#blog')}
              className="text-gray-700 hover:text-blue-600 font-medium transition-colors cursor-pointer"
            >
              Blog
            </a>
            <a
              href="#about"
              onClick={(e) => handleNavClick(e, '#about')}
              className="text-gray-700 hover:text-blue-600 font-medium transition-colors cursor-pointer"
            >
              Về chúng tôi
            </a>
            <a
              href="#contact"
              onClick={(e) => handleNavClick(e, '#contact')}
              className="text-gray-700 hover:text-blue-600 font-medium transition-colors cursor-pointer"
            >
              Liên hệ
            </a>
            <button
              onClick={() => setIsOpen(true)}
              className="relative bg-blue-600 text-white p-2 rounded-lg hover:bg-blue-700 transition-colors"
            >
              <ShoppingCart className="w-5 h-5" />
              {cartCount > 0 && (
                <span className="absolute -top-2 -right-2 bg-red-500 text-white text-xs font-bold rounded-full w-5 h-5 flex items-center justify-center">
                  {cartCount}
                </span>
              )}
            </button>
          </div>

          <button
            className="md:hidden text-gray-700"
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </div>

        {mobileMenuOpen && (
          <div className="md:hidden mt-4 pb-4 space-y-4 animate-fade-in">
            <a
              href="#"
              onClick={(e) => {
                handleNavClick(e, '#');
                setMobileMenuOpen(false);
              }}
              className="block text-gray-700 hover:text-blue-600 font-medium cursor-pointer"
            >
              Trang chủ
            </a>
            <a
              href="#products"
              onClick={(e) => {
                handleNavClick(e, '#products');
                setMobileMenuOpen(false);
              }}
              className="block text-gray-700 hover:text-blue-600 font-medium cursor-pointer"
            >
              Sản phẩm
            </a>
            <a
              href="#blog"
              onClick={(e) => {
                handleNavClick(e, '#blog');
                setMobileMenuOpen(false);
              }}
              className="block text-gray-700 hover:text-blue-600 font-medium cursor-pointer"
            >
              Blog
            </a>
            <a
              href="#about"
              onClick={(e) => {
                handleNavClick(e, '#about');
                setMobileMenuOpen(false);
              }}
              className="block text-gray-700 hover:text-blue-600 font-medium cursor-pointer"
            >
              Về chúng tôi
            </a>
            <a
              href="#contact"
              onClick={(e) => {
                handleNavClick(e, '#contact');
                setMobileMenuOpen(false);
              }}
              className="block text-gray-700 hover:text-blue-600 font-medium cursor-pointer"
            >
              Liên hệ
            </a>
            <button
              onClick={() => setIsOpen(true)}
              className="w-full relative bg-blue-600 text-white px-6 py-2 rounded-lg font-medium hover:bg-blue-700 transition-colors flex items-center justify-center"
            >
              <ShoppingCart className="w-5 h-5 mr-2" />
              Giỏ hàng
              {cartCount > 0 && (
                <span className="ml-2 bg-red-500 text-white text-xs font-bold rounded-full w-5 h-5 flex items-center justify-center">
                  {cartCount}
                </span>
              )}
            </button>
          </div>
        )}
      </nav>
    </header>
  );
}
