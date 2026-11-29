import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct DownloadResponse: Sendable {
    public let data: Data
    public let expectedBytes: Int64?
    public let suggestedFileName: SafeDownloadFileName?

    public init(data: Data, expectedBytes: Int64? = nil, suggestedFileName: SafeDownloadFileName? = nil) {
        self.data = data
        self.expectedBytes = expectedBytes
        self.suggestedFileName = suggestedFileName
    }
}

public protocol DownloadTransport: Sendable {
    func response(for request: DownloadRequest) async throws -> DownloadResponse
}

public actor FoundationDownloadTransport: DownloadTransport {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func response(for request: DownloadRequest) async throws -> DownloadResponse {
        var urlRequest = URLRequest(url: request.url)
        urlRequest.httpMethod = "GET"
        let result: (URLSession.AsyncBytes, URLResponse)
        do {
            result = try await session.bytes(for: urlRequest)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            if Task.isCancelled {
                throw CancellationError()
            }
            throw DownloadFailure(.transportUnavailable, operation: .transport)
        }
        guard let httpResponse = result.1 as? HTTPURLResponse else {
            result.0.task.cancel()
            throw DownloadFailure(.invalidResponse, operation: .transport)
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            result.0.task.cancel()
            throw DownloadFailure(.invalidResponse, operation: .transport)
        }
        if let maximumAllowedBytes = request.maximumAllowedBytes,
           httpResponse.expectedContentLength > maximumAllowedBytes {
            result.0.task.cancel()
            throw DownloadFailure(.responseTooLarge, operation: .transport)
        }

        var data = Data()
        if httpResponse.expectedContentLength > 0 {
            let maximumInitialCapacity: Int64 = 64 * 1024
            let initialCapacity = min(
                min(
                    httpResponse.expectedContentLength,
                    request.maximumAllowedBytes ?? maximumInitialCapacity
                ),
                maximumInitialCapacity
            )
            if initialCapacity <= Int64(Int.max) {
                data.reserveCapacity(Int(initialCapacity))
            }
        }
        do {
            for try await byte in result.0 {
                if Task.isCancelled {
                    throw CancellationError()
                }
                if let maximumAllowedBytes = request.maximumAllowedBytes,
                   Int64(data.count) >= maximumAllowedBytes {
                    throw DownloadFailure(.responseTooLarge, operation: .transport)
                }
                data.append(byte)
            }
        } catch let failure as DownloadFailure {
            result.0.task.cancel()
            throw failure
        } catch is CancellationError {
            result.0.task.cancel()
            throw CancellationError()
        } catch {
            result.0.task.cancel()
            if Task.isCancelled {
                throw CancellationError()
            }
            throw DownloadFailure(.transportUnavailable, operation: .transport)
        }
        if Task.isCancelled {
            throw CancellationError()
        }
        return DownloadResponse(
            data: data,
            expectedBytes: httpResponse.expectedContentLength > 0 ? httpResponse.expectedContentLength : nil
        )
    }
}
