import SwiftUI

struct SettingsView: View {
    @AppStorage(STORAGE_KEY_LANGUAGE) private var languageRaw: String = "en"
    @State private var selectedLang: AppLanguage = .en
    
    private var t: Translations { translations(for: selectedLang) }
    
    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 8) {
                    Text(t.settingsTitle)
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(AppTheme.titleGradient)
                    
                    Text(t.settingsSubtitle)
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.textTertiary)
                }
                .padding(.top, 40)
                
                // Language section
                VStack(alignment: .leading, spacing: 12) {
                    Text(t.selectLanguage)
                        .font(.system(size: 11, weight: .semibold))
                        .kerning(1)
                        .foregroundColor(AppTheme.textTertiary)
                        .textCase(.uppercase)
                    
                    VStack(spacing: 0) {
                        ForEach(Array(AppLanguage.allCases.enumerated()), id: \.element) { i, lang in
                            Button(action: {
                                selectedLang = lang
                                languageRaw = lang.rawValue
                            }) {
                                HStack {
                                    Text(lang.label)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(selectedLang == lang ? .white : Color.white.opacity(0.6))
                                    
                                    Spacer()
                                    
                                    if selectedLang == lang {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(AppTheme.accent)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                            }
                            
                            if i < AppLanguage.allCases.count - 1 {
                                Divider()
                                    .background(Color.white.opacity(0.06))
                                    .padding(.leading, 16)
                            }
                        }
                    }
                    .background(AppTheme.bgCard)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.07), lineWidth: 1)
                    )
                }
                
                Spacer()
            }
            .frame(maxWidth: AppTheme.maxContentWidth)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            selectedLang = AppLanguage(rawValue: languageRaw) ?? .en
        }
    }
}
