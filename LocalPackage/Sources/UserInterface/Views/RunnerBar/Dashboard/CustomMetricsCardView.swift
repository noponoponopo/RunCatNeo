/*
 CustomMetricsCardView.swift
 UserInterface

 Created by Takuto Nakamura on 2026/06/06.
 Copyright 2026 Kyome22 (Takuto Nakamura)

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

 http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.
 */

import AppKit
import DataSource
import Model
import SwiftUI

struct CustomMetricsCardView: View {
    var snapshot: CustomMetricsSnapshot
    var isFailed: Bool
    @Environment(\.appDependencies) private var appDependencies
    @State private var loadedIcon: NSImage?

    init(customMetricsBundle: CustomMetricsBundle) {
        self.snapshot = customMetricsBundle.snapshot
        self.isFailed = customMetricsBundle.isFailed
    }

    private var lastUpdatedDetail: String {
        if isFailed {
            String(localized: "failed", bundle: .module)
        } else {
            snapshot.lastUpdatedDate.formatted(.relative(presentation: .named))
        }
    }

    private var textOverflow: CustomMetricsTextOverflow {
        snapshot.textOverflow ?? .expand
    }

    private var contentLayout: CustomMetricsContentLayout {
        snapshot.contentLayout ?? .indented
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            cardContent
                .fixedSize(horizontal: false, vertical: true)
            ScrollView {
                cardContent
                    .fixedSize(horizontal: false, vertical: true)
            }
            .scrollIndicators(.visible)
        }
        .task(id: snapshot.iconURL) {
            loadedIcon = await loadIcon(from: snapshot.iconURL)
        }
    }

    @ViewBuilder
    private var cardContent: some View {
        Group {
            if contentLayout == .compact {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .center, spacing: 12) {
                        icon
                            .frame(width: 24, height: 24)
                        title
                    }
                    details(indented: false)
                }
            } else {
                HStack(alignment: .top, spacing: 12) {
                    icon
                        .frame(width: 24, height: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        title
                        details(indented: true)
                    }
                }
            }
        }
        .padding(.leading, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .materialCellStyle()
    }

    private var title: some View {
        Text(verbatim: snapshot.title)
            .lineLimit(textOverflow == .wrap ? nil : 1)
    }

    @ViewBuilder
    private var icon: some View {
        if let loadedIcon {
            Image(nsImage: loadedIcon)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        } else {
            Image(systemName: snapshot.displaySymbol)
                .resizable()
                .scaledToFit()
                .accessibilityHidden(true)
        }
    }

    private func loadIcon(from url: URL?) async -> NSImage? {
        guard let url, let data = try? await appDependencies.dataClient.fetch(url) else { return nil }
        return NSImage(data: data)
    }

    private func details(indented: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(snapshot.metrics.enumerated(), id: \.offset) { _, metric in
                    CustomMetricView(metric: metric, textOverflow: textOverflow)
                }
            }
            .padding(.leading, indented ? 8 : 0)
            Text("lastUpdated:\(lastUpdatedDetail)", bundle: .module)
                .font(.caption)
                .foregroundStyle(isFailed ? Color.red : Color.secondary)
                .padding(.leading, indented ? 8 : 0)
        }
    }
}
