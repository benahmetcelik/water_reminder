import 'package:flutter/material.dart';

/// Belirli bir ml eşiğinde açılan vücut kazanımı.
class WaterBenefit {
  final int mlThreshold;
  final String titleTr;
  final String titleEn;
  final String descriptionTr;
  final String descriptionEn;
  final IconData icon;

  const WaterBenefit({
    required this.mlThreshold,
    required this.titleTr,
    required this.titleEn,
    required this.descriptionTr,
    required this.descriptionEn,
    required this.icon,
  });

  String title(bool isTr) => isTr ? titleTr : titleEn;
  String description(bool isTr) => isTr ? descriptionTr : descriptionEn;
}

/// İçilen su miktarına göre vücuttaki değişimler / kazanımlar.
class WaterBenefits {
  static const List<WaterBenefit> list = [
    WaterBenefit(
      mlThreshold: 250,
      titleTr: 'Ağız ve boğaz nemlendi',
      titleEn: 'Mouth & throat hydrated',
      descriptionTr: 'Tükürük üretimi artar, ağız kuruluğu azalır.',
      descriptionEn: 'Saliva production increases, dry mouth decreases.',
      icon: Icons.water_drop,
    ),
    WaterBenefit(
      mlThreshold: 500,
      titleTr: 'Kan dolaşımı desteklendi',
      titleEn: 'Blood circulation supported',
      descriptionTr: 'Kan akışkanlığı artar, kalp yükü hafifler.',
      descriptionEn: 'Blood fluidity increases, heart load eases.',
      icon: Icons.favorite,
    ),
    WaterBenefit(
      mlThreshold: 750,
      titleTr: 'Enerji seviyeleri yükseldi',
      titleEn: 'Energy levels increased',
      descriptionTr: 'Hafif dehidrasyon giderilir, yorgunluk azalır.',
      descriptionEn: 'Mild dehydration relieved, fatigue decreases.',
      icon: Icons.bolt,
    ),
    WaterBenefit(
      mlThreshold: 1000,
      titleTr: 'Cilt nemlendi',
      titleEn: 'Skin hydrated',
      descriptionTr: 'Cilt elastikiyeti ve parlaklığı artar.',
      descriptionEn: 'Skin elasticity and glow improve.',
      icon: Icons.face,
    ),
    WaterBenefit(
      mlThreshold: 1250,
      titleTr: 'Konsantrasyon arttı',
      titleEn: 'Concentration improved',
      descriptionTr: 'Beyin fonksiyonları ve odaklanma desteklenir.',
      descriptionEn: 'Brain function and focus are supported.',
      icon: Icons.psychology,
    ),
    WaterBenefit(
      mlThreshold: 1500,
      titleTr: 'Toksin atılımı desteklendi',
      titleEn: 'Toxin elimination supported',
      descriptionTr: 'Böbrekler daha iyi çalışır, atıklar temizlenir.',
      descriptionEn: 'Kidneys work better, waste is cleared.',
      icon: Icons.clean_hands,
    ),
    WaterBenefit(
      mlThreshold: 1750,
      titleTr: 'Eklem ve kaslar desteklendi',
      titleEn: 'Joints & muscles supported',
      descriptionTr: 'Eklem sıvıları ve kas iyileşmesi desteklenir.',
      descriptionEn: 'Joint lubrication and muscle recovery supported.',
      icon: Icons.directions_run,
    ),
    WaterBenefit(
      mlThreshold: 2000,
      titleTr: 'Günlük hedefe yaklaşıyorsun!',
      titleEn: 'Approaching daily goal!',
      descriptionTr: 'Tüm vücut sistemleri su ile destekleniyor.',
      descriptionEn: 'All body systems are supported with water.',
      icon: Icons.emoji_events,
    ),
    WaterBenefit(
      mlThreshold: 2500,
      titleTr: 'Hedef aşıldı – Süper!',
      titleEn: 'Goal exceeded – Super!',
      descriptionTr: 'Vücudun ihtiyaç duyduğu suyu aldın.',
      descriptionEn: 'Your body got the water it needs.',
      icon: Icons.star,
    ),
  ];

  /// [consumedMl] ile açılmış tüm kazanımlar (eşiğe ulaşılmış olanlar).
  static List<WaterBenefit> unlockedAt(int consumedMl) {
    return list.where((b) => consumedMl >= b.mlThreshold).toList();
  }

  /// [consumedMl] ile henüz açılmamış ilk kazanım (sıradaki hedef).
  static WaterBenefit? nextAt(int consumedMl) {
    for (final b in list) {
      if (consumedMl < b.mlThreshold) return b;
    }
    return null;
  }

  /// [previousMl] ile [currentMl] arasında ilk kez açılan kazanım (yeni unlock).
  static WaterBenefit? newlyUnlocked(int previousMl, int currentMl) {
    for (final b in list) {
      if (previousMl < b.mlThreshold && currentMl >= b.mlThreshold) return b;
    }
    return null;
  }
}
