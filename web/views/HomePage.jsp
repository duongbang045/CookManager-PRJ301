<%-- Document : HomePage Created on : Oct 18, 2025, 10:02:45 PM Author : Admin
--%> <%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>  


<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Quản lý Công thức Nấu ăn</title>

        <!-- Bootstrap 5 CSS -->
        <link
            href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"
            rel="stylesheet"
            />

        <!-- Bootstrap Icons -->
        <link
            href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
            rel="stylesheet"
            />

        <style>
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }

            html {
                scroll-behavior: smooth;
            }

            body {
                background: radial-gradient(
                    circle at 20% 50%,
                    rgba(255, 107, 107, 0.15) 0%,
                    transparent 50%
                    ),
                    radial-gradient(
                    circle at 80% 80%,
                    rgba(254, 202, 87, 0.15) 0%,
                    transparent 50%
                    ),
                    linear-gradient(135deg, #faf8f4 0%, #f5f1eb 100%);
                min-height: 100vh;
                font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto,
                    "Helvetica Neue", Arial, sans-serif;
                position: relative;
                overflow-x: hidden;
                color: #1a1a1a;
            }

            /* Floating Background Elements */
            body::before {
                content: "";
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background-image: radial-gradient(
                    circle at 20% 50%,
                    rgba(255, 107, 107, 0.1) 0%,
                    transparent 50%
                    ),
                    radial-gradient(
                    circle at 80% 80%,
                    rgba(254, 202, 87, 0.1) 0%,
                    transparent 50%
                    ),
                    radial-gradient(
                    circle at 40% 20%,
                    rgba(255, 107, 107, 0.05) 0%,
                    transparent 50%
                    );
                animation: float 20s ease-in-out infinite;
                pointer-events: none;
                z-index: 0;
            }

            @keyframes float {
                0%,
                100% {
                    transform: translateY(0px) rotate(0deg);
                }
                50% {
                    transform: translateY(-20px) rotate(5deg);
                }
            }

            /* Hero Section Full Width - Glassmorphism */
            .hero-section-full {
                padding: 100px 0;
                position: relative;
                overflow: hidden;
            }

            .hero-title-large {
                font-size: clamp(2rem, 5vw, 4rem);
                font-weight: 900;
                color: #1a1a1a;
                margin-bottom: 30px;
                line-height: 1.1;
                letter-spacing: -0.02em;
            }

            .gradient-text {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
                background-clip: text;
            }

            .hero-subtitle-large {
                font-size: 1.25rem;
                color: #666;
                margin-bottom: 30px;
                line-height: 1.6;
            }

            .search-box-large {
                background: rgba(255, 255, 255, 0.7);
                backdrop-filter: blur(20px) saturate(180%);
                -webkit-backdrop-filter: blur(20px) saturate(180%);
                border-radius: 24px;
                padding: 0;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.06),
                    0 1px 2px rgba(0, 0, 0, 0.05), inset 0 1px 0 rgba(255, 255, 255, 0.8);
                border: 1px solid rgba(255, 255, 255, 0.4);
                display: flex;
                align-items: center;
                overflow: hidden;
                max-width: 650px;
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .search-box-large:hover {
                box-shadow: 0 12px 48px rgba(255, 107, 107, 0.15),
                    0 2px 4px rgba(0, 0, 0, 0.06), inset 0 1px 0 rgba(255, 255, 255, 0.9);
                transform: translateY(-2px);
            }

            .search-box-large:focus-within {
                box-shadow: 0 16px 64px rgba(255, 107, 107, 0.2),
                    0 4px 8px rgba(0, 0, 0, 0.08), inset 0 1px 0 rgba(255, 255, 255, 0.95);
                border-color: rgba(255, 107, 107, 0.3);
            }

            .search-box-large i {
                color: #ff6b6b;
                margin-left: 25px;
                font-size: 1.3rem;
            }

            .search-box-large input {
                border: none;
                outline: none;
                padding: 18px 25px;
                flex: 1;
                font-size: 1.1rem;
            }

            .btn-gradient-large {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                border: none;
                padding: 18px 35px;
                font-weight: 600;
                font-size: 1rem;
                white-space: nowrap;
                border-radius: 0 24px 24px 0;
                position: relative;
                overflow: hidden;
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .btn-gradient-large::before {
                content: "";
                position: absolute;
                top: 0;
                left: -100%;
                width: 100%;
                height: 100%;
                background: linear-gradient(
                    90deg,
                    transparent,
                    rgba(255, 255, 255, 0.3),
                    transparent
                    );
                transition: left 0.5s ease;
            }

            .btn-gradient-large:hover::before {
                left: 100%;
            }

            .btn-gradient-large:hover {
                box-shadow: 0 8px 24px rgba(255, 107, 107, 0.4);
                transform: translateY(-2px);
            }

            .stat-item {
                display: flex;
                align-items: center;
                gap: 15px;
                background: rgba(255, 255, 255, 0.6);
                backdrop-filter: blur(10px);
                -webkit-backdrop-filter: blur(10px);
                padding: 20px 25px;
                border-radius: 20px;
                box-shadow: 0 4px 16px rgba(0, 0, 0, 0.04),
                    0 1px 2px rgba(0, 0, 0, 0.04), inset 0 1px 0 rgba(255, 255, 255, 0.9);
                border: 1px solid rgba(255, 255, 255, 0.5);
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .stat-item:hover {
                transform: translateY(-5px) scale(1.02);
                box-shadow: 0 12px 32px rgba(255, 107, 107, 0.15),
                    0 2px 4px rgba(0, 0, 0, 0.04), inset 0 1px 0 rgba(255, 255, 255, 0.95);
                background: rgba(255, 255, 255, 0.8);
            }

            .stat-icon {
                font-size: 2.5rem;
            }

            .stat-value {
                font-size: 1.5rem;
                font-weight: 800;
                color: #ff6b6b;
            }

            .stat-label {
                font-size: 0.9rem;
                color: #666;
            }

            /* Floating Cards */
            .hero-image-wrapper {
                position: relative;
                height: 500px;
            }

            .floating-card {
                position: absolute;
                width: 250px;
                height: 300px;
                border-radius: 24px;
                overflow: hidden;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.15),
                    0 4px 12px rgba(0, 0, 0, 0.1);
                transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
                border: 1px solid rgba(255, 255, 255, 0.2);
            }

            .floating-card img {
                width: 100%;
                height: 100%;
                object-fit: cover;
            }

            .floating-card-overlay {
                position: absolute;
                bottom: 0;
                left: 0;
                right: 0;
                background: linear-gradient(
                    to top,
                    rgba(0, 0, 0, 0.85),
                    rgba(0, 0, 0, 0.3),
                    transparent
                    );
                color: white;
                padding: 24px;
                display: flex;
                align-items: center;
                gap: 12px;
                font-weight: 600;
                backdrop-filter: blur(10px);
                -webkit-backdrop-filter: blur(10px);
            }

            .floating-card-overlay i {
                font-size: 1.2rem;
                filter: drop-shadow(0 2px 4px rgba(0, 0, 0, 0.3));
            }

            .floating-card-1 {
                top: 0;
                left: 0;
                animation: float1 6s ease-in-out infinite;
            }

            .floating-card-2 {
                top: 100px;
                right: 0;
                animation: float2 7s ease-in-out infinite;
            }

            .floating-card-3 {
                bottom: 0;
                left: 50%;
                transform: translateX(-50%);
                animation: float3 8s ease-in-out infinite;
            }

            @keyframes float1 {
                0%,
                100% {
                    transform: translateY(0px) rotate(0deg);
                }
                50% {
                    transform: translateY(-20px) rotate(2deg);
                }
            }

            @keyframes float2 {
                0%,
                100% {
                    transform: translateY(0px) rotate(0deg);
                }
                50% {
                    transform: translateY(-25px) rotate(-2deg);
                }
            }

            @keyframes float3 {
                0%,
                100% {
                    transform: translate(-50%, 0px) rotate(0deg);
                }
                50% {
                    transform: translate(-50%, -15px) rotate(1deg);
                }
            }

            .floating-card:hover {
                transform: scale(1.05);
                z-index: 10;
            }

            /* Quick Actions */
            .quick-actions {
                padding: 0;
            }

            .quick-action-card {
                display: flex;
                flex-direction: column;
                align-items: center;
                justify-content: center;
                background: rgba(255, 255, 255, 0.6);
                backdrop-filter: blur(20px) saturate(180%);
                -webkit-backdrop-filter: blur(20px) saturate(180%);
                padding: 35px 25px;
                border-radius: 24px;
                text-decoration: none;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.06),
                    0 2px 8px rgba(0, 0, 0, 0.04), inset 0 1px 0 rgba(255, 255, 255, 0.9);
                border: 1px solid rgba(255, 255, 255, 0.5);
                transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
                position: relative;
                overflow: hidden;
            }

            .quick-action-card::before {
                content: "";
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: linear-gradient(
                    135deg,
                    rgba(255, 107, 107, 0.1) 0%,
                    rgba(254, 202, 87, 0.1) 100%
                    );
                opacity: 0;
                transition: opacity 0.3s ease;
            }

            .quick-action-card:hover::before {
                opacity: 1;
            }

            .quick-action-card:hover {
                transform: translateY(-8px) scale(1.02);
                box-shadow: 0 20px 60px rgba(255, 107, 107, 0.2),
                    0 4px 12px rgba(0, 0, 0, 0.06),
                    inset 0 1px 0 rgba(255, 255, 255, 0.95);
                border-color: rgba(255, 107, 107, 0.3);
            }

            .quick-action-icon {
                font-size: 3rem;
                margin-bottom: 12px;
                transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
                position: relative;
                z-index: 1;
            }

            .quick-action-card:hover .quick-action-icon {
                transform: scale(1.1) rotate(5deg);
            }

            .quick-action-text {
                font-weight: 600;
                color: #1a1a1a;
                text-align: center;
                font-size: 0.95rem;
                transition: color 0.3s ease;
                position: relative;
                z-index: 1;
            }

            .quick-action-card:hover .quick-action-text {
                color: #ff6b6b;
            }

            /* Hero Section */
            .hero-section {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                padding: 60px 0;
                margin-bottom: 50px;
                border-radius: 30px;
                box-shadow: 0 15px 50px rgba(255, 107, 107, 0.3);
                position: relative;
                overflow: hidden;
                animation: fadeInUp 0.8s ease-out;
            }

            @keyframes fadeInUp {
                from {
                    opacity: 0;
                    transform: translateY(30px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            .hero-section::before {
                content: "";
                position: absolute;
                top: -50%;
                right: -50%;
                width: 200%;
                height: 200%;
                background: radial-gradient(
                    circle,
                    rgba(255, 255, 255, 0.1) 1px,
                    transparent 1px
                    );
                background-size: 50px 50px;
                animation: movePattern 20s linear infinite;
            }

            .hero-section::after {
                content: "";
                position: absolute;
                top: -100px;
                right: -100px;
                width: 300px;
                height: 300px;
                background: radial-gradient(
                    circle,
                    rgba(255, 255, 255, 0.15) 0%,
                    transparent 70%
                    );
                border-radius: 50%;
                animation: pulse 4s ease-in-out infinite;
            }

            @keyframes movePattern {
                0% {
                    transform: translate(0, 0);
                }
                100% {
                    transform: translate(50px, 50px);
                }
            }

            @keyframes pulse {
                0%,
                100% {
                    transform: scale(1);
                    opacity: 0.5;
                }
                50% {
                    transform: scale(1.2);
                    opacity: 0.8;
                }
            }

            .hero-title {
                font-size: 3rem;
                font-weight: 800;
                margin-bottom: 20px;
                text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.1);
                position: relative;
                z-index: 1;
                animation: fadeInUp 1s ease-out 0.2s both;
            }

            .hero-subtitle {
                font-size: 1.2rem;
                margin-bottom: 30px;
                opacity: 0.95;
                position: relative;
                z-index: 1;
                animation: fadeInUp 1s ease-out 0.4s both;
            }

            /* Search Box */
            .search-box {
                background: rgba(255, 255, 255, 0.95);
                backdrop-filter: blur(10px);
                border-radius: 50px;
                padding: 0;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
                display: flex;
                align-items: center;
                overflow: hidden;
                position: relative;
                z-index: 1;
                transition: all 0.3s ease;
                animation: fadeInUp 1s ease-out 0.6s both;
            }

            .search-box:hover {
                box-shadow: 0 12px 40px rgba(255, 107, 107, 0.25);
                transform: translateY(-2px);
            }

            .search-box:focus-within {
                box-shadow: 0 15px 50px rgba(255, 107, 107, 0.35);
                transform: translateY(-3px);
            }

            .search-box i {
                color: #ff6b6b;
                margin-left: 20px;
                font-size: 1.2rem;
                transition: transform 0.3s ease;
            }

            .search-box:focus-within i {
                transform: scale(1.2);
            }

            .search-box input {
                border: none;
                outline: none;
                padding: 15px 20px;
                flex: 1;
                font-size: 1rem;
                background: transparent;
            }

            .search-box input::placeholder {
                color: #999;
                transition: color 0.3s ease;
            }

            .search-box input:focus::placeholder {
                color: #ff6b6b;
            }

            /* Buttons */
            .btn-gradient {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                border: none;
                padding: 12px 30px;
                border-radius: 30px;
                font-weight: 600;
                transition: all 0.3s ease;
                box-shadow: 0 4px 15px rgba(255, 107, 107, 0.3);
                position: relative;
                overflow: hidden;
            }

            .btn-gradient::before {
                content: "";
                position: absolute;
                top: 50%;
                left: 50%;
                width: 0;
                height: 0;
                border-radius: 50%;
                background: rgba(255, 255, 255, 0.3);
                transform: translate(-50%, -50%);
                transition: width 0.6s, height 0.6s;
            }

            .btn-gradient:hover::before {
                width: 300px;
                height: 300px;
            }

            .btn-gradient:hover {
                transform: translateY(-2px);
                box-shadow: 0 8px 25px rgba(255, 107, 107, 0.5);
                color: white;
            }

            .btn-gradient:active {
                transform: translateY(0);
                box-shadow: 0 2px 10px rgba(255, 107, 107, 0.3);
            }

            .btn-light-custom {
                background: white;
                color: #ff6b6b;
                border: 2px solid #ff6b6b;
                padding: 12px 20px;
                border-radius: 30px;
                font-weight: 600;
                transition: all 0.3s ease;
                position: relative;
                overflow: hidden;
            }

            .btn-light-custom::before {
                content: "";
                position: absolute;
                top: 0;
                left: -100%;
                width: 100%;
                height: 100%;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                transition: left 0.3s ease;
                z-index: -1;
            }

            .btn-light-custom:hover::before {
                left: 0;
            }

            .btn-light-custom:hover {
                color: white;
                transform: translateY(-2px);
                box-shadow: 0 6px 20px rgba(255, 107, 107, 0.3);
            }

            /* Stat Box */
            .stat-box {
                background: white;
                padding: 30px 20px;
                border-radius: 25px;
                text-align: center;
                box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
                transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                border: 2px solid transparent;
                position: relative;
                overflow: hidden;
            }

            .stat-box::before {
                content: "";
                position: absolute;
                top: 0;
                left: -100%;
                width: 100%;
                height: 100%;
                background: linear-gradient(
                    90deg,
                    transparent,
                    rgba(255, 107, 107, 0.1),
                    transparent
                    );
                transition: left 0.5s ease;
            }

            .stat-box:hover::before {
                left: 100%;
            }

            .stat-box:hover {
                transform: translateY(-8px) scale(1.02);
                border-color: #feca57;
                box-shadow: 0 15px 40px rgba(255, 107, 107, 0.25);
            }

            .stat-number {
                font-size: 2.5rem;
                font-weight: 800;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
                background-clip: text;
                transition: transform 0.3s ease;
            }

            .stat-box:hover .stat-number {
                transform: scale(1.1);
            }

            /* Section Title */
            .section-title {
                font-size: 2rem;
                font-weight: 800;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
                background-clip: text;
                margin-bottom: 30px;
                position: relative;
                padding-bottom: 15px;
                animation: fadeInUp 0.8s ease-out;
            }

            .section-title::after {
                content: "";
                position: absolute;
                bottom: 0;
                left: 0;
                width: 60px;
                height: 4px;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                border-radius: 2px;
                animation: slideInLeft 0.8s ease-out 0.3s both;
            }

            @keyframes slideInLeft {
                from {
                    width: 0;
                    opacity: 0;
                }
                to {
                    width: 60px;
                    opacity: 1;
                }
            }

            /* Category Card */
            .category-card {
                background: white;
                border-radius: 25px;
                overflow: hidden;
                transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                box-shadow: 0 6px 20px rgba(0, 0, 0, 0.1);
                cursor: pointer;
                border: 2px solid transparent;
                position: relative;
                perspective: 1000px;
            }

            .category-card::before {
                content: "";
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: linear-gradient(
                    135deg,
                    rgba(255, 107, 107, 0.05) 0%,
                    rgba(254, 202, 87, 0.05) 100%
                    );
                opacity: 0;
                transition: opacity 0.3s ease;
                z-index: 1;
            }

            .category-card:hover::before {
                opacity: 1;
            }

            .category-card:hover {
                transform: translateY(-10px) scale(1.02) rotateY(5deg);
                box-shadow: 0 20px 50px rgba(255, 107, 107, 0.35);
                border-color: #feca57;
            }

            .category-img {
                height: 180px;
                object-fit: cover;
                width: 100%;
                transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                position: relative;
                z-index: 0;
            }

            .category-card:hover .category-img {
                transform: scale(1.15) rotate(-2deg);
            }

            .category-title {
                font-weight: 700;
                color: #333;
                margin-bottom: 10px;
                transition: color 0.3s ease;
                position: relative;
                z-index: 2;
            }

            .category-card:hover .category-title {
                color: #ff6b6b;
            }

            /* Badge */
            .badge-custom {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                padding: 6px 18px;
                border-radius: 25px;
                font-size: 0.85rem;
                font-weight: 600;
                display: inline-block;
            }

            /* Recipe Card */
            .recipe-card {
                background: white;
                border-radius: 25px;
                overflow: hidden;
                transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                box-shadow: 0 6px 20px rgba(0, 0, 0, 0.1);
                height: 100%;
                border: 2px solid transparent;
                position: relative;
                perspective: 1000px;
            }

            .recipe-card::before {
                content: "";
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                bottom: 0;
                background: linear-gradient(
                    135deg,
                    rgba(255, 107, 107, 0.05) 0%,
                    rgba(254, 202, 87, 0.05) 100%
                    );
                opacity: 0;
                transition: opacity 0.3s ease;
                z-index: 1;
                pointer-events: none;
            }

            .recipe-card:hover::before {
                opacity: 1;
            }

            .recipe-card:hover {
                transform: translateY(-12px) rotateX(2deg);
                box-shadow: 0 25px 55px rgba(255, 107, 107, 0.35);
                border-color: #feca57;
            }

            .recipe-img {
                height: 250px;
                object-fit: cover;
                width: 100%;
                transition: transform 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
                position: relative;
                z-index: 0;
            }

            .recipe-card:hover .recipe-img {
                transform: scale(1.15) rotate(-2deg);
            }

            .recipe-meta {
                color: #666;
                font-size: 0.9rem;
                transition: color 0.3s ease;
                position: relative;
                z-index: 2;
            }

            .recipe-meta i {
                color: #ff6b6b;
                margin-right: 5px;
                transition: transform 0.3s ease;
            }

            .recipe-card:hover .recipe-meta i {
                transform: scale(1.2);
            }

            .author-info {
                transition: all 0.3s ease;
                position: relative;
                z-index: 2;
            }

            .recipe-card:hover .author-info {
                color: #ff6b6b;
                font-weight: 600;
            }

            /* Link Styling */
            .view-all-link {
                color: #ff6b6b;
                text-decoration: none;
                font-weight: 600;
                transition: all 0.3s ease;
                display: inline-flex;
                align-items: center;
                gap: 5px;
                position: relative;
            }

            .view-all-link::after {
                content: "";
                position: absolute;
                bottom: -5px;
                left: 0;
                width: 0;
                height: 2px;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                transition: width 0.3s ease;
            }

            .view-all-link:hover::after {
                width: 100%;
            }

            .view-all-link:hover {
                color: #feca57;
                transform: translateX(5px);
            }

            .view-all-link i {
                transition: transform 0.3s ease;
            }

            .view-all-link:hover i {
                transform: translateX(5px);
            }

            /* Main Container */
            main {
                position: relative;
                z-index: 1;
            }

            /* Removed section animation to prevent reload effect */

            /* Banner Section */
            .banner-section {
                padding: 60px 0;
                background: linear-gradient(
                    135deg,
                    rgba(255, 107, 107, 0.05) 0%,
                    rgba(254, 202, 87, 0.05) 100%
                    );
                border-radius: 32px;
                margin-bottom: 60px;
            }

            .banner-card {
                background: rgba(255, 255, 255, 0.8);
                backdrop-filter: blur(20px);
                border-radius: 24px;
                overflow: hidden;
                box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
                transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .banner-card:hover {
                transform: translateY(-8px);
                box-shadow: 0 30px 80px rgba(255, 107, 107, 0.2);
            }

            .banner-image {
                width: 100%;
                height: 100%;
                min-height: 350px;
                object-fit: cover;
            }

            .banner-card {
                height: 100%;
                min-height: 350px;
            }

            .banner-content {
                padding: 40px;
                height: 100%;
                display: flex;
                flex-direction: column;
                justify-content: center;
            }

            .recipe-badge {
                display: inline-block;
                padding: 8px 16px;
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                border-radius: 20px;
                font-size: 0.85rem;
                font-weight: 600;
                margin-bottom: 15px;
            }

            .recipe-stats {
                display: flex;
                gap: 20px;
                margin-top: 20px;
                flex-wrap: wrap;
            }

            .stat-item-small {
                display: flex;
                align-items: center;
                gap: 8px;
                color: #666;
                font-size: 0.9rem;
            }

            .stat-item-small i {
                color: #ff6b6b;
            }

            /* Featured Recipes Grid */
            .featured-grid {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
                gap: 30px;
                margin-top: 30px;
            }

            /* User Profile Card */
            .user-profile-card {
                background: rgba(255, 255, 255, 0.7);
                backdrop-filter: blur(20px);
                border-radius: 24px;
                padding: 30px;
                text-align: center;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.06);
                border: 1px solid rgba(255, 255, 255, 0.5);
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .user-profile-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 15px 40px rgba(255, 107, 107, 0.15);
            }

            .user-avatar {
                width: 100px;
                height: 100px;
                border-radius: 50%;
                object-fit: cover;
                border: 4px solid rgba(255, 107, 107, 0.2);
                margin-bottom: 15px;
            }

            .user-name {
                font-size: 1.2rem;
                font-weight: 700;
                color: #1a1a1a;
                margin-bottom: 8px;
            }

            .user-bio {
                color: #666;
                font-size: 0.9rem;
                margin-bottom: 15px;
            }

            .user-stats {
                display: flex;
                justify-content: center;
                gap: 20px;
                margin-top: 15px;
            }

            .user-stat {
                text-align: center;
            }

            .user-stat-value {
                font-size: 1.2rem;
                font-weight: 700;
                color: #ff6b6b;
            }

            .user-stat-label {
                font-size: 0.8rem;
                color: #999;
            }

            /* Blog Card */
            .blog-card {
                background: rgba(255, 255, 255, 0.7);
                backdrop-filter: blur(20px);
                border-radius: 24px;
                overflow: hidden;
                box-shadow: 0 8px 32px rgba(0, 0, 0, 0.06);
                border: 1px solid rgba(255, 255, 255, 0.5);
                transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            }

            .blog-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 15px 40px rgba(255, 107, 107, 0.15);
            }

            .blog-image {
                width: 100%;
                height: 200px;
                object-fit: cover;
            }

            .blog-content {
                padding: 25px;
            }

            .blog-date {
                color: #999;
                font-size: 0.85rem;
                margin-bottom: 10px;
            }

            .blog-title {
                font-size: 1.2rem;
                font-weight: 700;
                color: #1a1a1a;
                margin-bottom: 10px;
            }

            .blog-excerpt {
                color: #666;
                font-size: 0.9rem;
                line-height: 1.6;
            }

            /* Category Filter */
            .category-filter {
                display: flex;
                gap: 15px;
                flex-wrap: wrap;
                margin-bottom: 30px;
            }

            .category-badge {
                padding: 12px 24px;
                background: rgba(255, 255, 255, 0.7);
                backdrop-filter: blur(10px);
                border-radius: 25px;
                border: 2px solid transparent;
                color: #1a1a1a;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
                text-decoration: none;
            }

            .category-badge:hover {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                transform: translateY(-2px);
                box-shadow: 0 8px 20px rgba(255, 107, 107, 0.3);
            }

            .category-badge.active {
                background: linear-gradient(135deg, #ff6b6b 0%, #feca57 100%);
                color: white;
                border-color: transparent;
            }

            /* Scroll Animations */
            @keyframes fadeInLeft {
                from {
                    opacity: 0;
                    transform: translateX(-30px);
                }
                to {
                    opacity: 1;
                    transform: translateX(0);
                }
            }

            @keyframes fadeInRight {
                from {
                    opacity: 0;
                    transform: translateX(30px);
                }
                to {
                    opacity: 1;
                    transform: translateX(0);
                }
            }

            /* Removed stagger animations to prevent reload effect */

            /* Responsive */
            @media (max-width: 1200px) {
                .hero-image-wrapper {
                    height: 400px;
                }
                .floating-card {
                    width: 200px;
                    height: 250px;
                }
                .banner-content {
                    padding: 30px;
                }
            }

            @media (max-width: 992px) {
                .hero-title-large {
                    font-size: 2.5rem;
                }
                .hero-image-wrapper {
                    height: 350px;
                    margin-top: 40px;
                }
                .floating-card {
                    width: 180px;
                    height: 220px;
                }
                .floating-card-2 {
                    top: 80px;
                }
            }

            @media (max-width: 768px) {
                .hero-title-large {
                    font-size: 2rem;
                }
                .hero-subtitle-large {
                    font-size: 1rem;
                }
                .hero-image-wrapper {
                    height: 300px;
                }
                .floating-card {
                    width: 150px;
                    height: 180px;
                }
                .stat-item {
                    padding: 15px 20px;
                }
                .stat-icon {
                    font-size: 2rem;
                }
                .stat-value {
                    font-size: 1.2rem;
                }
                .search-box-large {
                    border-radius: 15px;
                }
                .search-box-large input {
                    padding: 15px 20px;
                    font-size: 1rem;
                }
                .btn-gradient-large {
                    padding: 15px 25px;
                    font-size: 0.9rem;
                }
                .recipe-img {
                    height: 200px;
                }
                .category-img {
                    height: 150px;
                }
                .stat-number {
                    font-size: 2rem;
                }
                .section-title {
                    font-size: 1.5rem;
                }
                .category-card:hover {
                    transform: translateY(-8px) scale(1.01);
                }
                .recipe-card:hover {
                    transform: translateY(-8px);
                }
                .quick-action-card {
                    padding: 20px 15px;
                }
                .quick-action-icon {
                    font-size: 2.5rem;
                }
                .banner-content {
                    padding: 25px 20px;
                }
                .banner-image,
                .banner-card {
                    min-height: 300px;
                }
                .recipe-stats {
                    gap: 10px;
                }
                .stat-item-small {
                    font-size: 0.85rem;
                }
            }

            @media (max-width: 576px) {
                .hero-section-full {
                    padding: 40px 0;
                }
                .hero-title-large {
                    font-size: 1.75rem;
                }
                .hero-image-wrapper {
                    height: 250px;
                }
                .floating-card {
                    width: 120px;
                    height: 150px;
                }
                .floating-card-overlay {
                    padding: 10px;
                    font-size: 0.8rem;
                }
                .stat-item {
                    padding: 12px 15px;
                    gap: 10px;
                }
                .stat-icon {
                    font-size: 1.5rem;
                }
                .stat-value {
                    font-size: 1rem;
                }
                .stat-label {
                    font-size: 0.8rem;
                }
                .search-box-large {
                    border-radius: 15px;
                }
                .btn-gradient-large {
                    padding: 12px 20px;
                    font-size: 0.85rem;
                }
                .search-box-large i {
                    margin-left: 15px;
                    font-size: 1.1rem;
                }
                .quick-action-card {
                    padding: 15px 10px;
                }
                .quick-action-icon {
                    font-size: 2rem;
                }
                .quick-action-text {
                    font-size: 0.85rem;
                }
                .banner-section {
                    padding: 40px 20px;
                }
                .banner-content {
                    padding: 20px 15px;
                }
                .banner-image,
                .banner-card {
                    min-height: 250px;
                }
                .recipe-stats {
                    flex-direction: column;
                    gap: 8px;
                }
                .category-filter {
                    gap: 10px;
                }
                .category-badge {
                    padding: 10px 18px;
                    font-size: 0.9rem;
                }
            }
        </style>
    </head>
    <body>
        <!-- ===== NAVBAR ===== -->
        <%@ include file="includes/navbar.jsp" %>

        <main class="container-fluid px-0">
            <!-- ===== HERO SECTION - Full Width ===== -->
            <section class="hero-section-full mb-5">
                <div class="container">
                    <div class="row align-items-center g-4">
                        <div class="col-lg-6 mb-4 mb-lg-0">
                            <h1 class="hero-title-large">
                                Khám phá Công thức
                                <span class="gradient-text">Ẩm thực</span>
                            </h1>
                            <p class="hero-subtitle-large">
                                Nơi chia sẻ đam mê ẩm thực và kết nối những người yêu nấu ăn.
                                Tìm kiếm công thức tuyệt vời từ cộng đồng yêu nấu ăn.
                            </p>

                            <form class="search-box-large mb-4" method="get" action="${pageContext.request.contextPath}/discover">
                                <i class="bi bi-search"></i>
                                <input
                                    type="text" name="search" maxlength="200"
                                    placeholder="Tìm kiếm món ăn, nguyên liệu..."
                                    />
                                <button class="btn btn-gradient-large">
                                    <i class="bi bi-search me-2"></i>Tìm kiếm
                                </button>
                            </form>

                            <div class="d-flex flex-wrap" style="gap: 15px">
                                <div class="stat-item">
                                    <div class="stat-icon">🍳</div>
                                    <div>
                                        <div class="stat-value">${publicStats.recipes}</div>
                                        <div class="stat-label">Công thức</div>
                                    </div>
                                </div>
                                <div class="stat-item">
                                    <div class="stat-icon">👥</div>
                                    <div>
                                        <div class="stat-value">${publicStats.accounts}</div>
                                        <div class="stat-label">Người dùng</div>
                                    </div>
                                </div>
                                <div class="stat-item">
                                    <div class="stat-icon">⭐</div>
                                    <div>
                                        <div class="stat-value">${publicStats.ratings}</div>
                                        <div class="stat-label">Đánh giá</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-6">
                            <div class="hero-image-wrapper">
                                <c:forEach items="${latestRecipes}" begin="0" end="2" var="preview" varStatus="previewIndex">
                                    <a href="${pageContext.request.contextPath}/recipedetail?id=${preview.recipeId}" class="floating-card floating-card-${previewIndex.count}">
                                        <img src="${(fn:startsWith(preview.image,'http') or fn:startsWith(preview.image,'/')) ? preview.image : pageContext.request.contextPath.concat('/images/').concat(preview.image)}" alt="<c:out value='${preview.title}'/>">
                                        <div class="floating-card-overlay"><span><c:out value="${preview.title}"/></span></div>
                                    </a>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <!-- ===== QUICK ACTIONS ===== -->
            <section class="quick-actions mb-5">
                <div class="container">
                    <div class="row g-3">
                        <div class="col-6 col-md-3">
                            <a href="recipe-form" class="quick-action-card">
                                <div class="quick-action-icon">➕</div>
                                <div class="quick-action-text">Thêm công thức</div>
                            </a>
                        </div>
                        <div class="col-6 col-md-3">
                            <a href="guide" class="quick-action-card">
                                <div class="quick-action-icon">📖</div>
                                <div class="quick-action-text">Xem hướng dẫn</div>
                            </a>
                        </div>
                        <div class="col-6 col-md-3">
                            <a href="discover?sort=popular" class="quick-action-card">
                                <div class="quick-action-icon">🏆</div>
                                <div class="quick-action-text">Công thức nổi bật</div>
                            </a>
                        </div>
                        <div class="col-6 col-md-3">
                            <a href="discover" class="quick-action-card">
                                <div class="quick-action-icon">🎯</div>
                                <div class="quick-action-text">Đề xuất hôm nay</div>
                            </a>
                        </div>
                    </div>
                </div>
            </section>

            <!-- ===== FEATURED BANNER ===== -->
            <section class="banner-section">
                <div class="container">
                    <c:if test="${not empty featured}">
                        <div class="row align-items-center g-4">
                            <div class="col-lg-6">
                                <div class="banner-card">
                                    <img
                                        src="${(fn:startsWith(featured.image,'http') or fn:startsWith(featured.image,'/')) 
                                               ? featured.image 
                                               : pageContext.request.contextPath.concat('/images/').concat(featured.image)}"
                                        class="banner-image"
                                        alt="${featured.title}"
                                        loading="lazy"
                                        />
                                </div>
                            </div>

                            <div class="col-lg-6">
                                <div class="banner-content">
                                    <!-- Danh mục của món nổi bật -->
                                    <span class="recipe-badge">
                                        <c:out value="${featured.categoryName}" />
                                    </span>

                                    <!-- Tiêu đề món ăn -->
                                    <h2
                                        style="font-size: 2rem; font-weight: 800; color: #1a1a1a; margin-bottom: 15px;"
                                        >
                                        <c:out value="${featured.title}" />
                                    </h2>

                                    <!-- Mô tả -->
                                    <p style="color: #666; margin-bottom: 20px; line-height: 1.7;">
                                        <c:if test="${not empty featured.description}">
                                            <c:if test="${fn:length(featured.description) > 180}">
                                                <c:out value="${fn:substring(featured.description, 0, 180)}" />...
                                            </c:if>
                                            <c:if test="${fn:length(featured.description) <= 180}">
                                                <c:out value="${featured.description}" />
                                            </c:if>
                                        </c:if>

                                        <c:if test="${empty featured.description}">
                                            Thuộc danh mục <strong><c:out value="${featured.categoryName}" /></strong>
                                            <c:if test="${not empty featured.difficulty}">
                                                • Độ khó: <strong><c:out value="${featured.difficulty}" /></strong>
                                            </c:if>
                                        </c:if>
                                    </p>



                                    <!-- Thống kê -->
                                    <div class="recipe-stats">
                                        <div class="stat-item-small">
                                            <i class="bi bi-clock"></i>
                                            <span><c:out value="${featured.cookingTime}" /> phút</span>
                                        </div>
                                        <div class="stat-item-small">
                                            <i class="bi bi-people"></i>
                                            <span><c:out value="${featured.servings}" /> người</span>
                                        </div>
                                        <div class="stat-item-small">
                                            <i class="bi bi-eye"></i>
                                            <span><c:out value="${featured.viewCount}" /> lượt xem</span>
                                        </div>
                                        <div class="stat-item-small">
                                            <i class="bi bi-heart-fill"></i>
                                            <span><c:out value="${featured.likeCount}" /> lượt thích</span>
                                        </div>
                                    </div>

                                    <!-- Link xem chi tiết -->
                                    <a href="recipedetail?id=${featured.recipeId}" class="btn btn-gradient mt-4">
                                        <i class="bi bi-book me-2"></i>Xem công thức đầy đủ
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:if>

                    <c:if test="${empty featured}">
                        <div class="alert alert-light text-center mt-4">
                            Chưa có công thức nổi bật nào được đăng.
                        </div>
                    </c:if>

                </div>
            </section>

            <!-- ===== CATEGORY FILTER ===== -->
            <section class="mb-5">
                <div class="container">
                    <div class="category-filter">
                        <!-- Nút “Tất cả” luôn hiển thị đầu tiên -->
                        <a href="listRecipe" class="category-badge active">Tất cả</a>

                        <!-- Lặp qua danh mục thật từ DB -->
                        <c:forEach var="cat" items="${categories}">
                            <c:url var="catUrl" value="listRecipe">
                                <c:param name="categoryId" value="${cat.categoryId}" />
                            </c:url>
                            <a href="${catUrl}" class="category-badge">
                                <c:out value="${cat.categoryName}" />
                            </a>
                        </c:forEach>
                    </div>
                </div>
            </section>

            <!-- ===== CÔNG THỨC ===== -->

            <section class="mb-5">
                <div class="container">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h2 class="section-title mb-0">Công thức Mới nhất</h2>
                        <a href="listRecipe" class="view-all-link">
                            Xem thêm <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>

                    <div class="row g-4">
                        <c:forEach var="r" items="${latestRecipes}" end="2">
                            <div class="col-md-6 col-lg-4">
                                <div class="recipe-card">
                                    <img
                                        src="${(fn:startsWith(r.image,'http') or fn:startsWith(r.image,'/')) 
                                               ? r.image 
                                               : pageContext.request.contextPath.concat('/images/').concat(r.image)}"
                                        class="recipe-img"
                                        alt="${r.title}"
                                        loading="lazy"
                                        />
                                    <div class="p-4">
                                        <span class="badge-custom mb-2">
                                            <c:out value="${r.categoryName}" />
                                        </span>
                                        <h5 class="mb-2 mt-2">
                                            <c:out value="${r.title}" />
                                        </h5>
                                        <p class="recipe-meta mb-3">
                                            <i class="bi bi-clock"></i>
                                            <c:out value="${r.cookingTime}" /> phút • 
                                            <i class="bi bi-people"></i>
                                            <c:out value="${r.servings}" /> người
                                        </p>
                                        <p class="text-muted mb-3">
                                            <c:choose>
                                                <c:when test="${not empty r.description}">
                                                    <c:if test="${fn:length(r.description) > 180}">
                                                        <c:out value="${fn:substring(r.description, 0, 180)}" />...
                                                    </c:if>
                                                    <c:if test="${fn:length(r.description) <= 180}">
                                                        <c:out value="${r.description}" />
                                                    </c:if>
                                                </c:when>
                                                <c:otherwise>
                                                    <em>Chưa có mô tả</em>
                                                </c:otherwise>
                                            </c:choose>
                                        </p>


                                        <div class="d-flex justify-content-between align-items-center">
                                            <div class="d-flex align-items-center">
                                                <img
                                                    src="${not empty r.avatar 
                                                           ? ((fn:startsWith(r.avatar,'http') or fn:startsWith(r.avatar,'/')) ? r.avatar 
                                                           : pageContext.request.contextPath.concat('/images/').concat(r.avatar))
                                                           : pageContext.request.contextPath.concat('/images/avatar.svg')}"
                                                    class="rounded-circle me-2"
                                                    width="35"
                                                    height="35"
                                                    alt="${r.displayName}"
                                                    />
                                                <small class="author-info">
                                                    <c:out value="${empty r.displayName ? 'Ẩn danh' : r.displayName}" />
                                                </small>
                                            </div>
                                            <a href="recipedetail?id=${r.recipeId}" class="btn btn-sm btn-gradient">
                                                Xem chi tiết
                                            </a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </section>
            <!-- ===== TOP CHEFS / USER PROFILES ===== -->
            <section class="mb-5">
                <div class="container">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h2 class="section-title mb-0">Tác giả trong cộng đồng</h2>
                        <a href="discover?sort=popular" class="view-all-link">
                            Xem tất cả <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>

                    <div class="row g-4">
                        <c:if test="${empty topChefs}">
                            <div class="col-12">
                                <div class="alert alert-light text-center">Chưa có dữ liệu đầu bếp.</div>
                            </div>
                        </c:if>

                        <c:forEach var="chef" items="${topChefs}">
                            <div class="col-6 col-md-4 col-lg-3">
                                <div class="user-profile-card">
                                    <img
                                        src="${not empty chef['avatar']
                                               ? ((fn:startsWith(chef['avatar'],'http') or fn:startsWith(chef['avatar'],'/'))
                                               ? chef['avatar']
                                               : pageContext.request.contextPath.concat('/images/').concat(chef['avatar']))
                                               : pageContext.request.contextPath.concat('/images/avatar.svg')}"
                                        class="user-avatar"
                                        alt="${chef['displayName']}"
                                        loading="lazy"
                                        />
                                    <div class="user-name"><c:out value="${chef['displayName']}" /></div>
                                    <div class="user-bio">
                                        <c:out value="${empty chef['bio'] ? 'Đầu bếp' : chef['bio']}" />
                                    </div>
                                    <div class="user-stats">
                                        <div class="user-stat">
                                            <div class="user-stat-value"><c:out value="${chef['recipeCount']}" /></div>
                                            <div class="user-stat-label">Công thức</div>
                                        </div>
                                        <div class="user-stat">
                                            <div class="user-stat-value"><c:out value="${chef['totalLikes']}" /></div>
                                            <div class="user-stat-label">Lượt thích</div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </section>

            <!-- ===== BLOG / COOKING TIPS ===== -->
            <section class="mb-5">
                <div class="container">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h2 class="section-title mb-0">Mẹo Nấu Ăn & Blog</h2>
                        <a href="guide" class="view-all-link">
                            Xem tất cả <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>

                    <div class="row g-4">
                        <div class="col-md-6 col-lg-4">
                            <div class="blog-card">
                                <img
                                    src="https://images.unsplash.com/photo-1556910103-1c02745aae4d?w=600"
                                    class="blog-image"
                                    alt="Blog"
                                    />
                                <div class="blog-content">
                                    <div class="blog-date">
                                        <i class="bi bi-book me-2"></i>Tài liệu tham khảo bên ngoài
                                    </div>
                                    <h5 class="blog-title">
                                        10 Mẹo Nấu Ăn Cho Người Mới Bắt Đầu
                                    </h5>
                                    <p class="blog-excerpt">
                                        Khám phá những bí quyết nấu ăn cơ bản giúp bạn tự tin hơn
                                        trong bếp...
                                    </p>
                                    <a href="https://www.24h.com.vn/am-thuc/10-meo-nau-an-don-gian-nhung-chi-dau-bep-nha-hang-5-sao-moi-biet-c460a994870.html" class="btn btn-sm btn-gradient mt-3">Đọc thêm</a>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6 col-lg-4">
                            <div class="blog-card">
                                <img
                                    src="https://cdn2.tuoitre.vn/thumb_w/730/2017/hinh-2-1509351656954.jpg"
                                    class="blog-image"
                                    alt="Blog"
                                    />
                                <div class="blog-content">
                                    <div class="blog-date">
                                        <i class="bi bi-book me-2"></i>Tài liệu tham khảo bên ngoài
                                    </div>
                                    <h5 class="blog-title">Cách Chọn Nguyên Liệu Tươi Ngon</h5>
                                    <p class="blog-excerpt">
                                        Hướng dẫn chi tiết cách chọn lựa nguyên liệu tươi ngon để
                                        món ăn ngon hơn...
                                    </p>
                                    <a href="https://tuoitre.vn/cach-lua-chon-thuc-pham-tuoi-song-an-toan-20171030152313181.htm" class="btn btn-sm btn-gradient mt-3">Đọc thêm</a>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-6 col-lg-4">
                            <div class="blog-card">
                                <img
                                    src="https://images.unsplash.com/photo-1551218808-94e220e084d2?w=600"
                                    class="blog-image"
                                    alt="Blog"
                                    />
                                <div class="blog-content">
                                    <div class="blog-date">
                                        <i class="bi bi-book me-2"></i>Tài liệu tham khảo bên ngoài
                                    </div>
                                    <h5 class="blog-title">Công Thức Nước Sốt Bí Mật</h5>
                                    <p class="blog-excerpt">
                                        Chia sẻ công thức các loại nước sốt đặc biệt từ các đầu bếp
                                        hàng đầu...
                                    </p>
                                    <a href="https://fptshop.com.vn/tin-tuc/dien-may/cach-lam-nuoc-sot-kinh-doanh-177039" class="btn btn-sm btn-gradient mt-3">Đọc thêm</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </section>
        </main>

        <!-- ===== Footer ===== -->
        <%@ include file="includes/footer.jsp" %>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

        <script>
            // Removed fade-in animation to prevent double loading on refresh

            // Intersection Observer for scroll animations
            const observerOptions = {
                threshold: 0.1,
                rootMargin: "0px 0px -50px 0px",
            };

            const observer = new IntersectionObserver(function (entries) {
                entries.forEach((entry) => {
                    if (entry.isIntersecting) {
                        entry.target.style.opacity = "1";
                        entry.target.style.transform = "translateY(0)";
                    }
                });
            }, observerOptions);

            // Observe all cards
            document
                    .querySelectorAll(".category-card, .recipe-card")
                    .forEach((card) => {
                        card.style.opacity = "0";
                        card.style.transform = "translateY(30px)";
                        card.style.transition =
                                "opacity 0.6s ease-out, transform 0.6s ease-out";
                        observer.observe(card);
                    });

            // Add parallax effect to hero section
            window.addEventListener("scroll", function () {
                const scrolled = window.pageYOffset;
                const heroSection = document.querySelector(".hero-section");
                if (heroSection) {
                    heroSection.style.transform = `translateY(${scrolled * 0.3}px)`;
                }
            });

            // Search box focus effect
            const searchInput = document.querySelector(".search-box input");
            if (searchInput) {
                searchInput.addEventListener("focus", function () {
                    this.parentElement.style.transform = "scale(1.02)";
                });

                searchInput.addEventListener("blur", function () {
                    this.parentElement.style.transform = "scale(1)";
                });
            }

            // Add click ripple effect to buttons
            document
                    .querySelectorAll(".btn-gradient, .btn-light-custom")
                    .forEach((button) => {
                        button.addEventListener("click", function (e) {
                            const ripple = document.createElement("span");
                            const rect = this.getBoundingClientRect();
                            const size = Math.max(rect.width, rect.height);
                            const x = e.clientX - rect.left - size / 2;
                            const y = e.clientY - rect.top - size / 2;

                            ripple.style.width = ripple.style.height = size + "px";
                            ripple.style.left = x + "px";
                            ripple.style.top = y + "px";
                            ripple.classList.add("ripple");

                            this.appendChild(ripple);

                            setTimeout(() => {
                                ripple.remove();
                            }, 600);
                        });
                    });

            // Counter animation for stats
            function animateCounter(element, target) {
                let current = 0;
                const increment = target / 50;
                const timer = setInterval(() => {
                    current += increment;
                    if (current >= target) {
                        element.textContent = target + "+";
                        clearInterval(timer);
                    } else {
                        element.textContent = Math.floor(current) + "+";
                    }
                }, 30);
            }

            // Observe stat boxes for counter animation
            const statObserver = new IntersectionObserver(
                    function (entries) {
                        entries.forEach((entry) => {
                            if (entry.isIntersecting) {
                                const statNumber = entry.target.querySelector(".stat-number");
                                if (statNumber && !statNumber.dataset.animated) {
                                    const text = statNumber.textContent;
                                    const number = parseInt(text.replace(/[^0-9]/g, ""));
                                    statNumber.dataset.animated = "true";
                                    animateCounter(statNumber, number);
                                }
                            }
                        });
                    },
                    {threshold: 0.5}
            );

            document.querySelectorAll(".stat-box").forEach((box) => {
                statObserver.observe(box);
            });
        </script>

        <style>
            .ripple {
                position: absolute;
                border-radius: 50%;
                background: rgba(255, 255, 255, 0.6);
                transform: scale(0);
                animation: ripple-animation 0.6s ease-out;
                pointer-events: none;
            }

            @keyframes ripple-animation {
                to {
                    transform: scale(4);
                    opacity: 0;
                }
            }
        </style>
    </body>
</html>
